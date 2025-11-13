ActiveAdmin.register_page "Event Calender" do

  menu :parent => "Others",if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") ||  current_user.role.eql?("Teacher") }
  
  content title: "Maktab Yearly Calendar ", only: :index do
    render 'admin/key_events/event_calender'
  end

 	controller do
    private

    def check_auth
    	@authorize = current_user.admin? || current_user.role.eql?("Teacher")
    end

    def authorize_access!
    	if !check_auth
    		authorize! :index, @authorize
    	end
    end
  end
end