class ApplicationController < ActionController::Base
	include MailMerge

  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

# check_authorization :unless => :do_not_check_authorization?
#   check_authorization unless: :activeadmin_resource?
  
#   private
#   def activeadmin_resource?
#     self.class.ancestors.include? ActiveAdmin::BaseController
#   end

  def access_denied(exception)
  	# session[:return_to] = request.referer
  	redirect_to admin_root_url, :alert => exception.message
    # Rails.logger.error "access denied! '#{exception.message}'"
  end

end
