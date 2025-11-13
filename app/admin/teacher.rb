ActiveAdmin.register Teacher do
      active_admin_import validate: true,
            template_object: ActiveAdminImport::Model.new(
                hint: "file will be imported with such header format (DO NOT INCLUDE HEADERS): 'name','address','city','postcode','contact','email','emergencyno_1', 'emergencyno_2', 'emergencyno_3'",
                csv_headers: ["name","address","city","postcode","contact","email", "emergencyno_1", "emergencyno_2", "emergencyno_3"]
                )
menu priority: 3

permit_params :name, :address, :postcode, :contact, :email, :user_id, :active, :crb_checked, :crb_checked_on, :deleted_at, :dbs_ref, :emergencyno_1, :emergencyno_2, :emergencyno_3, :is_disabled, :special_needs, :specialneeds_notes, :disabilities_note, :doctors_name,
:employee_number, :start_date, :job_title, :nationality, :NI_number, :salary, :working_hours, :marital_status, :gender, :contract_type, :dob, :leaving_date, :city

  action_item(:show, only: :show, if: proc{ can? :manage, Student}) do
      link_to "Print", admin_teacher_path(teacher,  format: "pdf")
  end

  action_item(:new, only: :show, if: proc{ can? :manage, Payment}) do
    link_to "Pay Salary", new_admin_teacher_wage_path(teacher)
  end

  action_item(:salary_report, only: :show, if: proc{ can? :manage, Payment}) do
    link_to "Salary Report", salary_report_admin_teacher_path(teacher,  format: "pdf")
  end


filter :name
filter :email
filter :crb_checked, label: "DBS checked"
filter :employee_number
filter :gender, :as => :select, :collection => ([["Male","male"], ["Female", "female"]])
filter :contract_type, :as => :select, :collection => ([["Full Time","full time"], ["Part time", "part time"], ["Fixed-term", "fixed-term"], ["Zero hours", "zero hours"]])

if APP_CONFIG['sendemailtoteachers'] == 'enable'
    batch_action :email, form: {subject: :text, message: :textarea}, confirm: "Please enter the subject and the message below", if: proc{ can? :manage, Teacher } do |ids, inputs|
      Teacher.find(ids).each do |teacher|
        if teacher.email.present?
        TeacherMailer.general_email(teacher, inputs[:message], inputs[:subject], teacher.email).deliver_now
        end
      end
      redirect_to collection_path, notice: "The batch email has been sent to all the users you selected."
    end
  end

index as: :grid do |teacher|
  div class: 'wrapper' do 
    div class: "box #{teacher.id}" do
      a href: admin_teacher_path(teacher) do
        h4 teacher.name.titleize
      # link_to("#{teacher.name.capitalize}", admin_teacher_path(teacher))
      end
      span teacher.full_address
    end
  end
end

  index default: true do
    #     columns_to_exclude = ["name"]
    # (Teacher.column_names - columns_to_exclude).each do |c|
    #   column c.to_sym
    # end
    selectable_column if can? :manage, Teacher
    column ("Name"), sortable: "teachers.name" do |teacher|
      link_to(teacher.name.titleize, admin_teacher_path(teacher))
    end
    column :contact
    column :email
    column ("Gender"), sortable: "gender" do |teacher|
      if teacher.gender.present? 
        teacher.gender.capitalize
      end
    end
    actions dropdown: true do |teacher|
      if current_user.admin? || current_user.role.eql?("Supervisor")
          item "Pay Salary", new_admin_teacher_wage_path(teacher)
          item "View Salaries", admin_teacher_wages_path(teacher)
      end
    end
  end

  show :title => proc{ |teacher| teacher.name.titleize } do
    tabs do
      tab 'Teacher Details' do
        attributes_table do
          row ("name") { |teacher| teacher.name.titleize }
          row :address
          row :city
          row :postcode
          row :contact
          row :email
          row :crb_checked
            if teacher.crb_checked?
          row :crb_checked_on
          row :dbs_ref
          end
          row :dob
          if teacher.dob?
          row('Age') { |t| t.teacher_age}
          else
            row('Age') {"no date of birth defined"}
          end
        end
  columns do
    column do
      panel "Emergency contact details" do
        attributes_table_for teacher do
        row ("Emergency contact 1") { teacher.emergencyno_1 }
        row ("Emergency contact 2") { teacher.emergencyno_2 }
        row ("Emergency contact 3") { teacher.emergencyno_3 }
        end
      end
    end
  end
   active_admin_comments
end

  tab 'Medical Details' do
    attributes_table_for teacher do
              row :doctors_name
              row :special_needs
                if teacher.special_needs?
              row ("Special Needs Notes:") {teacher.specialneeds_notes}
                end
              row :is_disabled
                if teacher.is_disabled?
              row ("Disabilities notes:") {|teacher| teacher.disabilities_note}
            end
        end 
  end
       tab 'Employment Details' do
        attributes_table_for teacher do
          row :employee_number
          row :start_date
          if teacher.leaving_date?
          row :leaving_date
          else
          row ("leaving date") {"Currently working"}
          end
          row :job_title
          row :nationality
          row :NI_number
          row :salary
          row :working_hours
          row :marital_status
          row :contract_type
        end
     end 
     tab 'Salary' do 
      table_for teacher.wages.order('paid_on DESC').limit(12) do
        column ("Reference") { |t| t.id }
        column ("Amount") { |t| number_to_currency(t.amount, unit: "£")}
        column ("Type") { |t| t.payment_type}
        column ("Salary Month") { |t| t.paid_on.strftime("%B %Y")}
        column ("Paid on") { |t| t.created_at.to_formatted_s(:long)}
        column("Action")  do |t|
          link_to "Edit", edit_admin_wage_path(t) 
        end
        column("")  do |t|
          link_to "View", admin_wage_path(t) 
        end
      end
           table_for teacher do
      column ("Total Paid") { h3 number_to_currency(teacher.wages.sum(:amount), unit: "£") }
    end
     end 
end

end

form do |f|
  f.inputs "Teacher Details" do
    f.input :name, hint: "is a required field"
    f.input :address, hint: "e.g. 10 some street"
    f.input :city, hint: "Enter the name of the city"
    f.input :postcode, hint: "e.g. E12 1TY"
    f.input :contact, hint: "is a required field"
    f.input :email, hint: "is a required field"
    f.input :dob, label: "Date of birth"
    f.input :gender, :as => :select, :collection => ([["Male","male"], ["Female", "female"]])
    f.input :crb_checked, label: "DBS checked"
    f.input :crb_checked_on, hint: "Enter the date DBS checked on"
    f.input :dbs_ref, hint: "Enter the DBS ref number"
    f.inputs 'Medical Details' do
    f.input :doctors_name, hint: 'Name of teachers GP'
    f.input :is_disabled, label: "Does the teacher have Disabilities?"
    f.input :disabilities_note, label: "if yes, please specify"
    f.input :special_needs, label: "Does the teacher have any Special teaching/medical needs?"
    f.input :specialneeds_notes, label: "if yes, please specify"
    end
    f.inputs 'Emergency Details' do
    f.input :emergencyno_1, label: "Emergency contact 1", hint: "Enter emergency contact number 1"
    f.input :emergencyno_2, label: "Emergency contact 2", hint: "Enter emergency contact number 2"
    f.input :emergencyno_3, label: "Emergency contact 3", hint: "Enter emergency contact number 3"
    end
    f.inputs 'Employment Details' do
    f.input :contract_type, :as => :select, :collection => ([["Full Time","full time"], ["Part time", "part time"], ["Fixed-term", "fixed-term"], ["Zero hours", "zero hours"]]), label: "Type of contract"
    f.input :employee_number, hint: "Enter employee number"
    f.input :start_date, hint: "Enter date when employee started maktab/madrasah"
    f.input :leaving_date, hint: "Enter date when employee left maktab/madrasah"
    f.input :job_title, hint: "e.g. Arabic Teacher"
    f.input :nationality, hint: "Enter nationality"
    f.input :NI_number, hint: "Enter the national insurance number"
    f.input :salary, hint: "Enter employee yearly salary e.g. 15000"
    f.input :working_hours, hint: "Weekly working hours"
    f.input :marital_status, hint: "e.g. Married, Single"
    end
    f.input :user_id, :input_html => { :value => current_user.id }, as: :hidden
    f.actions
  end
end

sidebar :Classroom_Details, only: :show do
  attributes_table_for teacher.level do 
    if teacher.level.present?
    row ("Classroom") { teacher.level.try(:name) }
  else
    h3 "No classroom assigned"
  end
  end
end

sidebar :Salary_Details, only: :show do
  table_for teacher do 
    if teacher.wages.present?
      column ("Total Salary Paid"){ number_to_currency(teacher.wages.sum(:amount), unit: "£") }
    else
      h3 "No Salary Paid Yet"
    end
  end
end

  # need to call member action for Activeadmin to call def method
   member_action :restore, :method=>:get do
    authorize! :delete, Teacher
      @teacher = Teacher.with_deleted.find(params[:id])
      if @teacher.deleted?
      @teacher.restore(:recursive => true)
      redirect_to admin_teacher_path(@teacher), notice: 'Teacher was successfully Restored.'
    else
      redirect_to admin_teacher_url, alert: 'You can not restore this teacher'
    end
   end

   member_action :delete, :method=>:get do
    authorize! :delete, Teacher
      @teacher = Teacher.with_deleted.find(params[:id])
      if @teacher.deleted?
      @teacher.really_destroy!
      redirect_to admin_archived_teachers_url, notice: 'teacher was successfully Deleted from the database.'
    else
      redirect_to admin_teacher_url, alert: 'You can not delete this teacher'
    end
   end

  member_action :salary_report, :method => :get do
    authorize! :salary_report, Teacher
    @teacher = Teacher.find(params[:id])
    @payments_month = @teacher.wages.group_by { |payment| payment.paid_on.beginning_of_month }
      respond_to do |format|
       # format.html
       format.pdf do
          pdf = SalaryteacherreportPdf.new(@teacher, @payments_month, view_context)
          send_data pdf.render, filename: "#{@teacher.name}.pdf", type: "application/pdf",
          disposition: 'inline'
        end
      end
  end

     controller do
    def show
      @teacher = Teacher.find(params[:id])
        respond_to do |format|
         format.html
           format.pdf do
            pdf = TeacherPdf.new(@teacher, view_context)
            send_data pdf.render, filename: "Type List for #{@teacher.name}.pdf", type: "application/pdf",
            disposition: 'inline'
          end
        end
    end

  end

end