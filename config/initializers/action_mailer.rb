
require Rails.root.join('app/mailers/interceptors/utm_interceptor')

Rails.application.config.action_mailer.interceptors << UtmInterceptor


