# Load the Rails application.
require File.expand_path('../application', __FILE__)

# Initialize the Rails application.
# Rails.application.initialize!
# Rails.application.routes.default_url_options[:host] = APP_CONFIG['domain']
# ActionMailer::Base.smtp_settings = {
#   :user_name => APP_SENDGRID["sgusername"],
#   :password => APP_SENDGRID["sgpassword"],
#   :domain => 'e-maktab.co.uk',
#   :address => 'smtp.sendgrid.net',
#   :port => 587,
#   :authentication => :plain,
#   :enable_starttls_auto => true
# }


Rails.application.initialize!
Rails.application.routes.default_url_options[:host] = "localhost:3000"
ActionMailer::Base.smtp_settings = {
  :user_name => "yuvasoftest@gmail.com",
  :password => "yuva12345678",
  :domain => 'gmail.com',
  :address => 'smtp.gmail.com',
  :port => 587,
  :authentication => :plain,
  :enable_starttls_auto => true
}