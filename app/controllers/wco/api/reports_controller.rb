
class Wco::Api::ReportsController < Wco::ApiController

  before_action :decode_simple_api_key

  wrap_parameters false

  ##
  ## PUT config, actually
  ##
  # def add_config
  #   @report = Wco::Report.unscoped.find params[:id]
  #   authorize! :update, @report
  #   @report.config_json = request.raw_post
  #   if @report.save
  #     render json: { status: :ok, message: 'added config to a report.' }
  #   else
  #     render json: { status: :not_ok, message: "Could not add config to report: #{@report.errors.full_messages.join(', ')}." }
  #   end
  # end

  def create
    # params[:report][:tag_ids]&.delete ''

    @report = Wco::Report.new params[:report].permit!
    @report.author = Wco::Profile.find_by email: current_user.email
    authorize! :create, @report

    if params[:skip_by]
      existing = Wco::Report.find_by( params[:skip_by] => params[:report][params[:skip_by]] ) rescue nil
      if existing
        puts!(existing, "already exists")
        render json: { message: 'already exists' }
        return
      end
    end

    if params[:tags_slugs]
      tags = Wco::Tag.where( :slug.in => params[:tags_slugs] )
      @report.tag_ids += tags.map(&:id)
    end

    if @report.save
      render json: { status: :ok, message: @report.attributes }
    else
      render json: { status: :not_ok, message: "Could not create a report: #{@report.errors.full_messages.join(', ')}." }
    end
  end

end
