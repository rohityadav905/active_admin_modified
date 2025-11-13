ActiveAdmin.register Wage do

menu :parent => "Others"

belongs_to :teacher, :optional => true
permit_params :amount, :payment_type, :paid_on, :teacher_id

action_item(:show, only: :show, if: proc{ can? :manage, Wage}) do
	link_to "Print Payslip", pay_slip_admin_wage_path(wage,  format: "pdf")
end

filter :teacher
filter :payment_type, :as => :select, :collection => ([["Cash"],
            ["Cheque"],
            ["Bank"]])
filter :paid_on
filter :id

index :title => "Wages" do
  selectable_column if can? :manage, Level
  id_column
  column :amount
  column :teacher
  column :payment_type
  column :paid_on
  actions dropdown: true do |wage|
  end
end

show :title => proc { |wage| "Wage ##{wage.id}" } do
	attributes_table do
	  row :id
	  row :amount
	  row :payment_type
	  row :paid_on
	  row :teacher
	  row :created_at
	  row :updated_at
	end
end

form do |f|
  f.inputs 'New Wage' do
  f.input :amount, hint: "The monthly wage being paid to the teacher"
  f.input :payment_type, :as => :select, :collection => ([["Cash"],
            ["Cheque"],
            ["Bank"]]), hint: "How is this wage being paid"
  f.input :paid_on, hint: "the date wage being paid on"
  f.input :teacher
  end
    f.actions
end

member_action :pay_slip, :method => :get do
	@wage = Wage.find(params[:id])
	    respond_to do |format|
     format.html
     format.pdf do
        pdf = SalaryPdf.new(@wage, view_context)
        send_data pdf.render, filename: "Wage #{@wage.id}.pdf", type: "application/pdf",
        disposition: 'inline'
      end
    end
  end

member_action :restore, :method=>:get do
	authorize! :delete, Wage
      @wage = Wage.with_deleted.find(params[:id])
      if @wage.deleted?
	      @wage.restore
	      redirect_to admin_wage_path(@wage), notice: 'Salary was successfully Restored.'
	      else
	      redirect_to admin_teacher_url, alert: 'You can not restore this salary'
      end
end

member_action :delete, :method=>:get do
    authorize! :delete, Wage
      @wage = Wage.with_deleted.find(params[:id])
      if @wage.deleted?
	      @wage.really_destroy!
	      redirect_to admin_archived_wages_url, notice: 'Salary was successfully Deleted from the database.'
      else
      redirect_to admin_wage_url, alert: 'You can not delete this salary'
    end
end

end
