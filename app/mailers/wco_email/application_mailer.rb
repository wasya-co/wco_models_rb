# encoding: utf-8

##
## test:
##   WcoEmail::ApplicationMailer.test_email.deliver_now
##
class WcoEmail::ApplicationMailer < ActionMailer::Base

  default from: 'WasyaCo Consulting <no-reply@wasya.co>'
  helper(Wco::ApplicationHelper)

  layout 'mailer'


  def forwarder_notify msg_id
    @msg = WcoEmail::Message.find msg_id
    mail( to:      "poxlovi@gmail.com",
          subject: "POX::#{@msg.subject}" )
  end

  def notify_self params
    subject = params[:subject] || 'default subject'
    body = params[:body] || 'default body'
    mail( from: DEFAULT_FROM,
      to:       DEFAULT_RECIPIENT,
      subject:  subject,
      body:     body,
      content_type: "text/text",
    );
  end

  def option_alert option
    @option = option
    mail({
      :to => option.profile.email,
      :subject => "IshManager Option Alert :: #{option.ticker}",
    })
  end

  def send_context_email ctx_id
    @ctx         = Ctx.find ctx_id
    @renderer    = self.class.renderer ctx: @ctx
    rendered_str = @renderer.render_to_string("/wco_email/email_layouts/_#{@ctx.tmpl.layout}")

    donotsend_tags = Wco::Tag.donotsend.sons + [ Wco::Tag.donotsend ]
    if ( @ctx.lead.tags & donotsend_tags ).any?
      @ctx.update({ unsubscribed_at: Time.now })
      return
    end

    if @ctx.lead.unsubscribed_at.present?
      @ctx.update({ unsubscribed_at: Time.now })
      return
    end

    ## for binding only
    @lead     = @ctx.lead
    lead      = @lead
    @leadset  = @ctx.lead.leadset
    leadset   = @leadset
    rendered_subject = ERB.new( @ctx.subject ).result( binding )

    if @ctx.lead.leadset.mangle_subject || @ctx.email_template.mangle_subject
      ## From: https://www.ascii-code.com/
      n1 = 33
      n2 = 64
      ch1 = ( rand(n2-n1)+n1 ).chr ## ('UTF-8')
      ch2 = ( rand(n2-n1)+n1 ).chr
      if rendered_subject.last.ord >= n1 &&
         rendered_subject.last.ord <= n2
        space_idx = rendered_subject.rindex(/ /)
        rendered_subject = rendered_subject[0...space_idx]
      end
      rendered_subject = "#{rendered_subject} #{ ch1 }#{ ch2 }"
    end

    @ctx.update({
      rendered_str:     rendered_str,
      sent_at:          Time.now,
      rendered_subject: rendered_subject,
    })

    profile = Wco::Profile.find_by email: @ctx.from_email
    delivery_options = {
      address:   profile.smtp_host,
      authentication:      'login',
      enable_starttls_auto: true,
      password:  profile.smtp_password,
      port:      profile.smtp_port,
      user_name: profile.smtp_username,
    };

    headers['x-utm-cid'] = @lead.id.to_s

    mail( from:    @ctx.from_email,
          to:      @ctx.to_email,
          cc:      @ctx.cc,
          bcc:     @ctx.bcc_self ? @ctx.from_email : nil, # DEFAULT_BCC
          subject: rendered_subject,
          body:    rendered_str,
          content_type: "text/html",
          delivery_method_options: delivery_options )
  end

  def shared_galleries profiles, gallery
    return if profiles.count == 0
    @gallery        = gallery
    @domain         = Rails.application.config.action_mailer.default_url_options[:host]
    @galleries_path = IshManager::Engine.routes.url_helpers.galleries_path
    @gallery_path   = IshManager::Engine.routes.url_helpers.gallery_path(@gallery.slug)
    mail( :to => '314658@gmail.com',
          :bcc => profiles.map { |p| p.email },
          :subject => 'You got new shared galleries on pi manager' )
  end

  def stock_alert watch_id
    @watch = Iro::OptionWatch.find watch_id
    mail({
      to: @watch.profile.email,
      subject: "Iro Watch Alert :: #{@watch.ticker} is #{@watch.direction} #{@watch.mark}."
    })
  end

  def test_email
    mail( to: DEFAULT_RECIPIENT, subject: "Test email at #{Time.now}" )
  end


  def self.renderer ctx:
    out = self.new
    out.instance_variable_set( :@ctx,              ctx )
    out.instance_variable_set( :@lead,             ctx.lead )
    out.instance_variable_set( :@leadset,          ctx.lead.leadset )
    out.instance_variable_set( :@utm_tracking_str, ctx.utm_tracking_str )
    out.instance_variable_set( :@unsubscribe_url,  ctx.unsubscribe_url )
    out.instance_variable_set( :@config,           ctx.config )
    out.instance_variable_set( :@renderer,         out )
    return out
  end

end
