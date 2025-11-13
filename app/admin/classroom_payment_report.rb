ActiveAdmin.register_page "Classroom Payment Reports" do

  
	menu :parent => "Reports", priority: 4,if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") }
  content title: "Payment Report by Classrooms", only: :index do
    render 'admin/reports/payment_reports/classroom_payment_report'
  end

  controller do
    
    def index
      @students = []      
    end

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