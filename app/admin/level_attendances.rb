ActiveAdmin.register_page "Classroom Attendances" do
	menu :parent => "Reports", priority: 1,if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") }
	content only: :index do
    render 'admin/reports/level_attendances/report'
  end

  controller do
    private

    def check_auth
    	@authorize = current_user.admin? || current_user.role.eql?("Supervisor")
    end

    def authorize_access!
    	if !check_auth
    		authorize! :index, @authorize
    	end      
    end
  end
  
end