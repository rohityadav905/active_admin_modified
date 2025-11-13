ActiveAdmin.register Student do
  active_admin_import validate: true,
   # hint: "file will be imported with such header format: 'Name','address','postcode','mobile','email'",
    headers_rewrites: { :'mobile' => :parent_id, :'type' => :type_id },
    before_batch_import: ->(importer) {
      mobile = importer.values_at(:parent_id)
      # classroom = importer.values_at(:level_id)
      type = importer.values_at(:type_id)
      # replacing author name with author id
      parents   = Parent.where(mobile: mobile).pluck(:mobile, :id)
      # levels   = Level.where(name: classroom).pluck(:name, :id)
      types = Type.where(name: type).pluck(:name, :id)

      options1 = Hash[*parents.flatten]
      # options = Hash[*levels.flatten] # #{"Jane" => 2, "John" => 1}
      options3 = Hash[*types.flatten]
      importer.batch_replace(:parent_id, options1)
      # importer.batch_replace(:level_id, options) #replacing "Jane" with 1, etc
      importer.batch_replace(:type_id, options3)
    },
    after_batch_import: ->(importer) {
      importer.csv_lines.each do |csv|
        @student = Student.find_by(first_name: csv[0], last_name: csv[1], dob: csv[4], gender: csv[6], status: csv[5], created_at: csv[13])
        csv[10].split(",").each do  |level|
          @level = Level.find_by_name(level.strip)
          LevelsStudent.find_or_create_by(level_id: @level.id, student_id: @student.id) if @level && @student
        end
      end
    }

  menu priority: 2

  belongs_to :parent, :optional => true

  permit_params :first_name, :last_name, :name, :gender, :address, :postcode, :parent_id, :user_id, :status, :classroom, :deleted_at, :discount,
    :dob, :start_date, :end_date, :level_id, :student_type, :ethnicity_group, :is_disabled, :special_needs, :students_count, :mobile, :email,
    :specialneeds_notes, :disabilities_note, :school_name, :doctors_name, :pickup_dropoff, :outstanding_fee, :student_ref, :type_id, :emergencyno_1, :emergencyno_2, :emergencyno_3,
    payments_attributes:[:id, :student_id, :amount, :payment_type, :payment_for, :paid, :payment_from, :payment_until, :payment_term, :paid_on],
    attendances_attributes:[:present, :attendance_date, :id, :student_id, :level_id],
    incidents_attributes:[:id, :entry_no, :description, :place_of_incident, :incident_type,
    :incident_date,
    :action_take,
    :first_aid,
    :concerned_notes,
    :reported_by,
    :student_id], level_ids: []

  #config.clear_action_items!

  action_item(:new, only: :show, if: proc{ can? :manage, Payment}) do
    link_to "Make Payment", new_admin_student_payment_path(student)
  end

  action_item(:show, only: :show, if: proc{ can? :manage, Payment}) do
    link_to "Print", admin_student_path(student,  format: "pdf")
  end

  action_item(:payment_report, only: :show, if: proc{ can? :manage, Payment}) do
    link_to "Payment Report", payment_report_admin_student_path(student,  format: "pdf")
  end

  action_item( only: :show) do
    form.render partial: 'get_reward'
  end


  filter :first_name
  filter :last_name
  filter :dob, if: proc { can? :manage, Student }
  filter :gender, :as => :select, :collection => ([["Male","male"], ["Female", "female"]])
  filter :levels,
     collection: -> { Level.all.order('name ASC')},
     label: 'Classroom'
  filter :type,
     collection: -> { Type.all.order('name ASC')},
     label: 'Student Type'
  filter :ethnicity_group, :as => :select, :collection => ([["Indian"],
            ["Pakistani"],
            ["Bangladeshi"],
            ["Afghan"],
            ["Arab"],
            ["Any other Asian background", "Other Asian background"],
            ["Caribbean"],
            ["African"],
            ["Any other Black background", "Other Black background"],
            ["White and Black Caribbean"],
            ["White and Black African"],
            ["White and Asian"],
            ["Any other mixed background", "Other mixed background"],
            ["Chinese"],
            ["British"],
            ["Irish"],
            ["Indonesian"],
            ["Any other White background", "Other White background"],
            ["Any other ethnic group", "Other"]])
  filter :outstanding_fee, as: :range_select, if: proc { can? :manage, Student }
  filter :student_ref
  filter :parent

  batch_action :change_class, form: -> { {level: Level.pluck(:name, :id)} }, if: proc{ can? :manage, Student }  do |ids, inputs|
    Student.find(ids).each do |student|
        student.level_id = inputs[:level]
        student.save
    end
      redirect_to collection_path, notice: "The class has been changed."
  end

  batch_action :change_status, form: {status: %w[applied enrolled shortlist waitinglist]}, if: proc{ can? :manage, Student }  do |ids, inputs|
    Student.find(ids).each do |student|
      student.status = inputs[:status]
      student.save
    end
    redirect_to collection_path, notice: "The status has been changed."
  end

  batch_action :Update_fee, form: {outstanding_fee: :text}, if: proc{ can? :manage, Student }  do |ids, inputs|
    Student.find(ids).each do |student|
      student.outstanding_fee = inputs[:outstanding_fee]
      student.save
    end
    redirect_to collection_path, notice: "The fee has been successfully updated."
  end

  scope :all, if: proc{ can? :manage, Student } do |student|
    if current_user.role.eql?("Supervisor")
      student.where(type_id: current_user.type_id.to_i)
    elsif current_user.role.eql?("Teacher")
      ids = current_user.levels.collect(&:students).flatten.collect(&:id)
      studs=Student.where(id: ids)
      if params[:commit].eql?('Filter')
        Student.where(id: (studs & student))
      end
    else
      student
    end
  end

  scope :all, default: true , if: proc{ can? :read, Student } do |student|
    if current_user.role.eql?("Supervisor")
      student.where(type_id: current_user.type_id.to_i)
    elsif current_user.role.eql?("Teacher")
      ids = current_user.levels.collect(&:students).flatten.collect(&:id)
      students = Student.where(id: ids)
      if params[:commit].eql?('Filter')
        students = Student.where(id: (students & student))
      end
      student = students
    else
      student
    end
  end

## for dynamic scoping

# Type.find_each do |t|
#   scope t.name do |students|
#     students.where(status: 'enrolled', :type_id => t)
#   end
# end

  scope :enrolled, default: true, if: proc{ can? :manage, Student } do |student|
    if current_user.role.eql?("Supervisor")
      student.where(status: 'enrolled', type_id: current_user.type_id.to_i)
    elsif current_user.role.eql?("Teacher")
      ids = current_user.levels.collect(&:students).flatten.collect(&:id)
      Student.where(status: 'enrolled', id: ids)
    else
      student.where(status: 'enrolled')
    end

   end

  scope :applied, if: proc{ can? :manage, Student } do |student|
    if current_user.role.eql?("Supervisor")
      student.where(status: 'applied', type_id: current_user.type_id.to_i)
    elsif current_user.role.eql?("Teacher")
      ids = current_user.levels.collect(&:students).flatten.collect(&:id)
      Student.where(status: 'applied', id: ids)
    else
      student.where(status: 'applied')
    end
  end
  scope :Short_List, if: proc{ can? :manage, Student } do |student|
    if current_user.role.eql?("Supervisor")
      student.where(status: 'shortlist', type_id: current_user.type_id.to_i)
    elsif current_user.role.eql?("Teacher")
      ids = current_user.levels.collect(&:students).flatten.collect(&:id)
      Student.where(status: 'shortlist', id: ids)
    else
      student.where(status: 'shortlist')
    end
  end
  scope :Waiting_List, if: proc{ can? :manage, Student } do |student|
    if current_user.role.eql?("Supervisor")
      student.where(status: 'waitinglist', type_id: current_user.type_id.to_i)
    elsif current_user.role.eql?("Teacher")
      ids = current_user.levels.collect(&:students).flatten.collect(&:id)
      Student.where(status: 'waitinglist', id: ids)
    else
      student.where(status: 'waitinglist')
    end
  end

  if APP_CONFIG['sendemailtostudents'] == 'enable'
    batch_action :email, form: {subject: :text, message: :textarea}, confirm: "Please enter the subject and the message below", if: proc{ can? :manage, Student } do |ids, inputs|
      Student.find(ids).each do |student|
        StudentMailer.general_email(student, inputs[:message], inputs[:subject], student.email).deliver_now
      end
      redirect_to collection_path, notice: "The batch email has been sent to all the users you selected."
    end
  end

index as: :grid do |student|
  div class: 'wrapper' do
    div class: "box #{student.id}" do
      a href: admin_student_path(student) do
      h4 "#{student.first_name.capitalize} #{student.last_name.capitalize}"
    end
    h6 student.levels.first.try(:name)
    span status_tag (student.status)
    end
  end
end

  index default: true do
    selectable_column if can? :manage, Student
      column ("Name"), sortable: "students.last_name" do |student|
        link_to("#{student.first_name.capitalize} #{student.last_name.capitalize}", admin_student_path(student), class: 'tooltip', :data => {:'tooltip-content' => "#tooltip_content_#{student.id}"} )
      end
      column "Parent", :class => "tooltip_templates" do |student|
        if student.parent.present?
          span :id => "tooltip_content_#{student.id}" do
            h6 "Parent: #{student.parent.try(:name)}"
            h6 "Address: #{student.parent.try(:address)}" if can? :manage, Student
            h6 "Mobile: #{student.parent.try(:mobile)}"
          end
        end
      end
      column ("Classroom") do |student|
        if student.levels.present?
          link_to "#{student.levels.first.try(:name)}", admin_level_path(student.levels.first.id)
        end
      end
      column ("Student Type"), :type, sortable: 'types.name'
      column("Status") { |student| status_tag (student.status) }
        if current_user.admin? || current_user.role.eql?("Supervisor")
      column ("Outstanding fee"), sortable: "students.outstanding_fee" do |student|
        number_to_currency(student.outstanding_fee, unit: "£")
      end
    end
    actions dropdown: true do |student|
      if current_user.admin? || current_user.role.eql?("Supervisor")
        item "Make Payment", new_admin_student_payment_path(student)
        # item "Log Attendance", new_admin_student_attendance_path(student: student.id)
        # item "View all payments", admin_student_payments_path(student)
      end
        item "Log Incident", new_admin_student_incident_path(student)
        item "View all Incident", admin_student_incidents_path(student)
    end
  end

  show :title => proc { |student| "#{student.first_name.capitalize} #{student.last_name.capitalize}" } do
    tabs do
      tab 'Student' do
        attributes_table do
          row ("First Name") {|student| student.first_name.capitalize}
          row ("Last Name") {|student| student.last_name.capitalize}
          row :mobile if can? :manage, Student
          row :email if can? :manage, Student
          row :address if can? :manage, Student
          row :postcode if can? :manage, Student
          row :dob if can? :manage, Student
          row ("gender") { |student| student.gender.capitalize}
          row('Age') { |s| s.student_age}
        end
  columns do
    column do
      panel "Registration" do
        attributes_table_for student do
          row :start_date if can? :manage, Student
          row :end_date if can? :manage, Student
          row ("Classroom") { |student| "#{student.levels.first.try(:name)}" }
          row ("Student Type") { |student| student.type.try(:name)}
          row :student_ref if can? :manage, Student
          row("Status") { |student| status_tag (student.status) }
        end
      end
    end
    column do
      panel "Other info" do
        attributes_table_for student do
         row :ethnicity_group if can? :manage, Student
         row :school_name if can? :manage, Student
         row :pickup_dropoff
         row ("Emergency no 1") { student.emergencyno_1 }
         row ("Emergency no 2") { student.emergencyno_2 }
         row ("Emergency no 3") { student.emergencyno_3 }
        end
      end
    end
  end
    active_admin_comments
          end
          if current_user.admin? || current_user.role.eql?("Supervisor")
          tab 'Medical' do
            attributes_table_for student do
              row :doctors_name
              row :special_needs
                if student.special_needs?
              row ("Special Needs Notes:") {student.specialneeds_notes}
                end
              row :is_disabled
                if student.is_disabled?
              row ("Disabilities notes:") {|student| student.disabilities_note}
            end
        end
      end
    end
      tab 'Attendance' do
         # h3 student.monthly_attendance
        form.render :partial => "calendar"
      end
      tab 'Incidents' do
        table_for student.incidents do
          if student.incidents.count == 0
            h1 "No Incidents logged"
           h3 link_to "Log an incident", new_admin_student_incident_path(student)
          else
          column ("id") { |i| link_to i.id, admin_incident_path(i)}
          column ("Description") { |incident| truncate(incident.description, omision: "....", length: 100) }
          column :incident_type
          column :incident_date
          column ("action") do |incident|
            link_to "View", admin_incident_path(incident)
          end
          end
        end
      end
      if current_user.admin? || current_user.role.eql?("Supervisor")
        tab 'Payments' do
          table_for student.payments.order('created_at DESC').limit(12) do
            column("Payment ID") { |pay| h3 link_to pay.id, admin_payment_path(pay)}
            column("Amount Paid") { |pay| h3 number_to_currency(pay.amount, unit: "£")}
            column("For") { |pay| h3 pay.payment_for}
            column("Type") { |pay| h3 pay.payment_type}
            column("Paid on") { |pay| h3 pay.paid_on}
            column("Action")  do |pay|
              link_to "Edit", edit_admin_payment_path(pay)
            end
          end
          table_for student do
            column ("Outstanding Fees") { h3 number_to_currency(student.outstanding_fee, unit: "£") }
          end

          h3 "Fee History"
          table_for student.audits.map{|audit| audit if audit.audited_changes["outstanding_fee"].present?}.compact.reverse.each do |audit|
            column ("Action") { |audit| audit.action }
            column ("auditable_type") {|audit| audit.auditable_type}
            column ("Last fee") { |audit|
              if audit.audited_changes["outstanding_fee"].class == Array
                audit.audited_changes["outstanding_fee"][0].to_f
              else
                audit.audited_changes["outstanding_fee"].to_f
              end
            }
            column ("Date") { |audit| audit.created_at.to_formatted_s(:short) }
            column ("By") do |audit|
              # user = audit.user_id
              u = User.find(audit.user_id)
              u.username
            end
          end
        end
      end
      tab 'Rewards' do
        table_for student.rewards.order('created_at ASC')  do
          index=0
          column("Reward") {|reward| index = index+1}
          column("Compliment") {|reward| reward.compliment}
          column("Vote") {|reward| reward.vote ? "+ve" : "-ve"}
        end
      end

  end
  end

  form do |f|
    f.inputs 'Details' do
      f.input :first_name
      f.input :last_name
      f.input :mobile
      f.input :email
      f.input :dob, :start_year => 2000, label: "Date of birth (YYYY/MM/DD)"
      f.input :gender, :as => :select, :collection => ([["Male","male"], ["Female", "female"]])
      f.input :address, hint: 'if same as parent leave blank'
      f.input :postcode, hint: 'if same as parent leave blank'
      f.input :ethnicity_group, :as => :select, :collection => ([["Indian", "Indian"],
        ["Pakistani", "Pakistani"],
        ["Bangladeshi", "Bangladeshi"],
        ["Afghan", "Afghan"],
        ["Arab", "Arab"],
        ["Any other Asian background", "Other Asian background"],
        ["Caribbean", "Caribbean"],
        ["African", "African"],
        ["Any other Black background", "Other Black background"],
        ["White and Black Caribbean", "White and Black Caribbean"],
        ["White and Black African", "White and Black African"],
        ["White and Asian", "White and Asian"],
        ["Any other mixed background", "Other mixed background"],
        ["Chinese", "Chinese"],
        ["British", "British"],
        ["Irish", "Irish"],
        ["Indonesian"],
        ["Any other White background", "Other White background"],
        ["Any other ethnic group", "Other"]])
      f.inputs 'Registration Details' do
      f.input :status, :as => :select, :collection=> ([["Applied", "applied"], ["Enrolled", "enrolled"], ["Shortlist", "shortlist"], ["Waitinglist", "waitinglist"]])
      f.input :type_id, :as => :select, collection: Type.all, lable: "Student Type"
      f.input :start_date, label: 'Starting Date', hint: 'date child will start maktab. Fees will be worked out on start date'
      f.input :end_date, label: 'Leaving Date', hint: 'childs leaving date or expected date or leave blank'
      f.input :discount, hint: "If selected, a #{APP_CONFIG['discount']}% sibling discount will be applied."
      f.input :pickup_dropoff, label: 'Who will drop off/pick up', :as => :select, :collection => ([["Mother", "mother"], ["Father", "Father"], ["Brother", "brother"], ["Sister", "sister"], ["Uncle", "Uncle"], ["Aunty", "Aunty"], ["Own their own", "own"]])
      f.input :student_ref, label: "Student Ref", hint: "add a custom student ref"
      f.input :school_name, hint: 'Name of the school the child goes'
      end
      f.inputs 'Medical Details' do
      f.input :doctors_name, hint: 'Name of childs GP'
      f.input :is_disabled, label: "Does the child have Disabilities?"
      f.input :disabilities_note, label: "if yes, please specify"
      f.input :special_needs, label: "Does the child have any Special Educational Needs?"
      f.input :specialneeds_notes, label: "if yes, please specify"
      end
      f.inputs 'Emergency Contact Details' do
      f.input :emergencyno_1, label: "Emergency number 1"
      f.input :emergencyno_2, label: "Emergency number 2"
      f.input :emergencyno_3, label: "Emergency number 3"
      end
      f.input :parent_id, :as => :select, collection: Parent.all
      f.input :user_id, :input_html => { :value => current_user.id }, as: :hidden
      f.inputs "Select Classrooms" do
        f.input :levels, label: "Classrooms", :as => :check_boxes
      end
      f.actions
    end
  end

sidebar :Fee_info, only: :show, if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") } do
  attributes_table_for student do
    row ("Balance") { number_to_currency(student.outstanding_fee, unit: '£') }
    row :discount
  end
end

sidebar :Parent_Details, only: :show do
  attributes_table_for student.parent do
    if student.parent.nil?
      else
        if student.parent.deleted?
          row :name
        else
          row('Name') { |p| link_to(p.name, admin_parent_path(p)) }
        end
        row :email if can? :manage, Parent
        row :mobile if can? :manage, Parent
      end
    end
end

sidebar :Siblings , only: :show do
if student.parent.present?
  table_for(student.parent.students.where.not(id: student.id)) do
    if student.parent.students.where.not(id: student.id).present?
      column do |student|
        if student.gender == 'female'
          link_to "#{student.name} (Sister)", admin_student_path(student)
        else
          link_to "#{student.name} (Brother)", admin_student_path(student)
        end
      end
    else
      h3 'No Sibling Present'
    end
  end
else
end
end

sidebar :Classroom_Details, only: :show do
  table_for(student.levels) do
    column do |level|
      link_to "#{level.name}", admin_level_path(level)
    end
  end
end

sidebar :Teacher_Details, only: :show do
  table_for student.levels do
    column ("Name") do |t|
      if t.teacher.present?
      link_to(t.teacher.try(:name), admin_teacher_path(t.teacher.id))
      end
    end
  end
end

# sidebar :attendance, only: :show do
#   attributes_table_for student do
#     h3 "Current Month: #{student.monthly_attendance}"
#     h3 "Last Month: #{student.last_monthly_attendance}"
#     h3 "Yearly: #{student.yearly_attendance}"
# end
# end

controller do
  def do_import
      path = params[:active_admin_import_model][:file].path
      CSV.foreach(path,headers: true) do |row|
        parents = Parent.pluck(:mobile)
        hash = row.to_hash
        type_name = hash["type"]
        classroom_name = hash["classroom"]
        type = Type.find_or_create_by(name:type_name, user_id:current_user.id)
        type.save(:validate => false)
        level = Level.find_or_create_by(name: classroom_name,user_id:current_user.id)
        if level.id.present?
          level = Level.find_or_create_by(name: classroom_name,user_id:current_user.id)
        else
          level = Level.find_or_create_by(name: classroom_name,days: [],user_id:current_user.id)
        end
        level.save(:validate => false)
        # student = Student.new(hash.reject!{|k| k=="type"})
        parent_id = nil
        if parents.include?hash["mobile"]
          @parent = Parent.find_by_mobile(hash["mobile"])
          parent_id = @parent.id
        end
        student = Student.new(hash.reject!{|k| k=="mobile"}.reject!{|k| k=="type"})
        student.type_id = type.id
        student.level_id = level.id
        student.parent_id = parent_id
        student.save
        LevelsStudent.create(level_id:level.id, student_id:student.id)
      end
        flash[:notice] = "Students was successfully imported."
        redirect_to import_admin_students_path
    end

  def scoped_collection
    super.includes :payments, :levels, :type, :parent
  end

  def index
    index! do |format|
      format.pdf {
      pdf = StudentindexPdf.new(@students, view_context)
      send_data pdf.render, filename: "Students_import.pdf", type: "application/pdf",
      disposition: 'inline'
    }
    end
  end

  def show
    @student = Student.find(params[:id])
    respond_to do |format|
      if current_user.admin? || @student.type_id.eql?(current_user.type_id) || current_user.levels.collect(&:students).flatten.collect(&:id).include?(@student.id)
        format.html
        format.pdf do
        pdf = StudentPdf.new(@student, view_context)
        send_data pdf.render, filename: "#{@student.first_name}_#{@student.last_name}.pdf", type: "application/pdf",
        disposition: 'inline'
        end
      else
        format.html { redirect_to root_url, alert: "You are not authorized to perform this action." }
        format.pdf  { redirect_to root_url, alert: "You are not authorized to perform this action." }
      end
    end
  end


#  before_filter :update_scopes, :only => :index

# def update_scopes
#   resource = active_admin_config

#   Type.find_each do |t|
#   next if resource.scopes.any? {|scope| scope.name == t.name }
#   resource.scopes << (ActiveAdmin::Scope.new t.name do |students|
#     students.where(status: 'enrolled', :type_id => t)
#   end)
# end

# resource.scopes.delete_if do |scope|
#   !(Type.all.any? {|t| scope.name == t.name} || ['all', 'applied'].include?(scope.name))
#   end
# end

end

  member_action :payment_report, :method => :get do
    authorize! :payment_report, Student
    @student = Student.find(params[:id])
    @payments_month = @student.payments.group_by { |payment| payment.created_at.beginning_of_month }
      respond_to do |format|
       # format.html
       format.pdf do
          pdf = PaymentreportPdf.new(@student, @payments_month, view_context)
          send_data pdf.render, filename: "#{@student.first_name}_#{@student.last_name}.pdf", type: "application/pdf",
          disposition: 'inline'
        end
      end
  end

# need to call member action for Activeadmin to call def method
  member_action :restore, :method=>:get do
    authorize! :restore, Student
    @student = Student.with_deleted.find(params[:id])
    if @student.deleted?
    @student.restore(:recursive => true)
    redirect_to admin_student_path(@student), notice: 'Student was successfully Restored.'
    else
      redirect_to admin_student_url, alert: 'You can not restore this student'
    end
  end

  member_action :delete, :method=>:get do
    authorize! :delete, Student
    @student = Student.with_deleted.find(params[:id])
    if @student.deleted?
      @student.really_destroy!
      redirect_to admin_archived_students_url, notice: 'Student was successfully Deleted from the database.'
    else
      redirect_to admin_student_url, alert: 'Can not delete this student'
    end
  end

end
