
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

      %(href=#{quote}#{url}#{separator}utm_source=#{user_id}&email=#{user_email}#{quote})
    end
  end
end
