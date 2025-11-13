ActiveAdmin.register_page "Student Outstanding Payment Reports" do

  
	menu :parent => "Reports", priority: 5,if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") }
  content title: "Outstanding Payment Report", only: :index do
    render 'admin/reports/payment_reports/outstanding_payment_report'
  end



  controller do
    
    def index
      if request.url.split('&').size.eql?(1)
        @students = []
      elsif params[:level_id].blank?
        @students = Student.all.map{|st| st if !st.outstanding_fee.nil? && !st.payments.payment_for_fee.present?}.compact
      elsif
        @level = Level.find_by_id(params[:level_id])
        @students = @level.students
      end
      @students = Student.where(id: @students)
      @students = @students.min_fee_students(params[:min]) if params[:min].present?
      @students = @students.max_fee_students(params[:max]) if params[:max].present?
      @students = @students.where(id: @students).paginate(:page => params[:page], :per_page => 30)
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