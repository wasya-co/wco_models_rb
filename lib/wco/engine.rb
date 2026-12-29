
module Wco

  class UtmInterceptor
    def self.delivering_email(message)
      email = message[:to]&.value
      cid   = message['x-utm-cid']&.value

      message.html_part.body = append_utm(message.html_part.body, cid, email) if message.html_part
      message.body = append_utm(message.body, cid, email) if message.html_part.nil?
    end

    def self.append_utm(body, cid, email)
      body.to_s.gsub(/href=(["'])(https?:\/\/.*?)\1/i) do
        quote = $1
        url = $2
        separator = url.include?('?') ? '&' : '?'

        %(href=#{quote}#{url}#{separator}utm_source=#{cid}&email=#{email}#{quote})
      end
    end
  end

  class Engine < ::Rails::Engine
    isolate_namespace Wco

    initializer 'wco.utm_interceptor' do
      ActiveSupport.on_load(:action_mailer) do
        register_interceptor Wco::UtmInterceptor
      end
    end
  end

end


## with nokogiri:
=begin

  module Wco

    class UtmInterceptor
      def self.delivering_email(message)
        email = message[:to]&.value
        cid   = message['x-utm-cid']&.value

        if message.html_part
          message.html_part.body = append_utm(
            message.html_part.body.decoded, cid, email
          )
        elsif message.mime_type == 'text/html'
          message.body = append_utm(message.body.decoded, cid, email)
        end
      end

      def self.append_utm(body, cid, email)
        doc = Nokogiri::HTML.fragment(body)

        doc.css('a[href]').each do |link|
          uri = URI.parse(link['href'])
          next unless uri.is_a?(URI::HTTP)

          params = URI.decode_www_form(uri.query || '')

          params << ['utm_source', cid] if cid.present?
          params << ['email', email] if email.present?

          uri.query = URI.encode_www_form(params)
          link['href'] = uri.to_s
        rescue URI::InvalidURIError
          next
        end

        doc.to_html
      end
    end

    class Engine < ::Rails::Engine
      isolate_namespace Wco

      initializer 'wco.utm_interceptor' do |app|
        app.config.action_mailer.interceptors << Wco::UtmInterceptor
      end
    end

  end

=end


