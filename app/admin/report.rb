ActiveAdmin.register_page "Student Attendances" do
	menu :parent => "Reports", priority: 2,if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") }
	content only: :index do
    render 'admin/reports/student_attendances/report'
  end

  action_item do
    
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