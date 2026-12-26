
require 'sidekiq'

class Wco::NewsvideoAllJob
  include Sidekiq::Job
  sidekiq_options queue: 'default'

  def perform id
    puts! id, 'Newsvideo generate job...'
    @newsvideo = Wco::Newsvideo.find id

    ## split
    if @newsvideo.newspartials.length == 0
      @newsvideo.do_split
    end

    ## generate all audio
    # @newsvideo.newspartials.each do |newspartial|
    #   Rails.env.production? ?
    #     Wco::NewspartialSpeechJob.perform_async(newspartial.id.to_s) :
    #     Wco::NewspartialSpeechJob.perform_sync( newspartial.id.to_s)
    # end
    @newsvideo.newspartials.each do |np|
      if !np.audio.present?
        np.generate_speech
      end
    end

    ## generate all video
    @newsvideo.newspartials.each do |np|
      if np.audio.present?
        if !np.video
          np.generate_video
        end
      end
    end

    ## combine
    out = @newsvideo.newspartials.map { |np| np.video.class.name }.uniq
    if out == [ 'Wco::Video' ]
      @newsvideo.only_combine
    end

    ## this must be a separate job:
    ##
    ## post to drupal
    # if @newsvideo.generated_video
    #   # tag_to_publish = Wco::Tag.find_by slug: 'to-piousbox_com'
    #   # @newsvideo.tag_ids.push tag_to_publish
    #   @newsvideo.save!
    # end
    ##
    ## tag as done.
    # tag = Wco::Tag.find_by slug: 'to-...-done'
    # @newsvideo.tag_ids.delete tag.id_to_s
    # @newsvideo.tag_ids.push tag_done.id.to_s


  end

end
