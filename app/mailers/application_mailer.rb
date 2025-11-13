class ApplicationMailer < ActionMailer::Base
  default from: "#{APP_CONFIG['name']} <noreply@gmail.com>"
  		  # reply_to: "#{APP_CONFIG['fromemail']}"
  layout 'mailer'
end
