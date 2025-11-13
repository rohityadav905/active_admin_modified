ActiveAdmin.register Parent do
  active_admin_import validate: true,
          template_object: ActiveAdminImport::Model.new(
              hint: "file will be imported with such header format (DO NOT INCLUDE HEADERS): 'name','address','city','postcode','country','mobile','email','home_phone','relationship(mother or father)'",
              csv_headers: ["name","address","city","postcode","country","mobile","email","home_phone","relationship"]
              )

  menu priority: 1 

  permit_params :name, :address, :postcode, :mobile, :email, :home_phone, :relationship, :user_id, :deleted_at, :notify, :city, :country,
        students_attributes:[:id, :parent_id, :first_name, :last_name, :status, :dob, :address, :postcode, :start_date, :end_date, :emergencyno_1, :emergencyno_2, :emergencyno_3, :level_id, :deleted_at, :outstanding_fee, :student_type, :discount, :ethnicity_group, :gender, :type_id, :_destroy, level_ids: []]

  action_item(:new, only: :show, if: proc{ can? :manage, Parent}) do
      link_to "New Child", new_admin_parent_student_path(params[:id])
  end

  action_item(only: :show) do
    form.render partial: 'show_letter' ,:locals => {:parent => parent }
  end

  action_item(only: :index) do
    form.render partial: 'show_student_letter' ,:locals => {:parent => parent }
  end

  filter :name
  filter :postcode
  filter :mobile
  filter :home_phone
  filter :email
  filter  :city
  filter :students_count

# after_create do |parent|
#   ParentMailer.welcome_email(self.parent).deliver_now
# end

  if APP_CONFIG['sendemailtoparents'] == 'enable'
    batch_action :email, form: {subject: :text, message: :textarea}, confirm: "Please enter the subject and the message below", if: proc{ can? :manage, Parent } do |ids, inputs|
      Parent.find(ids).each do |parent|
        if parent.email.present?
        ParentMailer.general_email(parent, inputs[:message], inputs[:subject], parent.email).deliver_now
        end
      end
      redirect_to collection_path, notice: "The batch email has been sent to all the users you selected."
    end
  end

index as: :grid do |parent|
  div class: 'wrapper' do 
    div class: "box #{parent.id}" do
      a href: admin_parent_path(parent) do
        h4 parent.name.titleize
      end
      span parent.full_address
    end
  end
end

  index default: true do
    selectable_column if can? :manage, Parent
    # column :id if can? :manage, Parent
    column ("Name"), sortable: "parents.name" do |parent|
      link_to(parent.name.titleize, admin_parent_path(parent))
    end
    column :mobile 
    column :email if can? :manage, Parent
    # column :home_phone if can? :manage, Parent
    column :students_count
      actions dropdown: true do |parent|
        if current_user.admin? || current_user.role.eql?("Supervisor")
          item "New Child", new_admin_parent_student_path(parent)
          item "View Siblings", admin_parent_students_path(parent)
        end
      end
   end

  show :title => proc {|parent| [parent.name.titleize]} do
    tabs do
      tab 'Parent details' do
        attributes_table do
        row ("name") { |parent| parent.name.titleize}
        row :address if can? :manage, Parent
        row :city if can? :manage, Parent
        row :postcode if can? :manage, Parent
        row :country if can? :manage, Parent
        row :home_phone 
        row :mobile 
        row :email if can? :manage, Parent
        row ("Relationship to child") {|parent| parent.try(:relationship).capitalize }
        row ("Map") do |parent|
          if parent.latitude.present? && parent.longitude.present?
          image_tag("https://maps.googleapis.com/maps/api/staticmap?center=#{parent.postcode}&zoom=16&size=600x300&maptype=roadmap
&markers=color:green%7Clabel:P%7C#{parent.latitude},#{parent.longitude}&key=AIzaSyAZoiN-C9hunzDJaXKCp_y6EvcvRlxIn1I")
        else
          "NO MAP AVAILABLE"
        end
        end
      end
  active_admin_comments
      end
    tab 'Students details' do
      table_for Student.joins(:parent).where(:parent_id => params[:id]) do 
        column("Student ID") { |student| link_to(student.id, admin_student_path(student.id)) }
        column("Student Name") { |student| link_to("#{student.first_name} #{student.last_name}", admin_student_path(student)) }
        column("Gender") { |student| student.gender.capitalize }
        column("Outstanding Fee") { |student| number_to_currency(student.outstanding_fee, unit: '£') }
      end
    end
  end
 end
  form do |f|
    f.inputs 'Parent Details' do
      f.input :name, hint: "Enter full name for parent"
      f.input :address, hint: "e.g. 10 some road"
      f.input :city, hint: "Enter the name of the city e.g. London"
      f.input :postcode, hint: "e.g. E15 1RQ"
      f.input :country, only: ["GB", "IE"], priority_countries: ["GB", "IE"], hint: "Select the name of the country"
      f.input :home_phone, hint: "Enter house number"
      f.input :mobile, hint: "Enter mobile number"
      f.input :email, hint: "Enter a valid email so notifications can be sent"
      f.input :relationship, :as => :select, :collection => ([["Father", 'Father'], ["Mother", 'Mother']])
      f.input :notify, :as => :radio, hint: "If yes an email will be sent to the parent."
      f.input :user_id, :input_html => { :value => current_user.id }, as: :hidden
    end
      f.inputs 'Student Details' do
        f.has_many :students, heading: false, allow_destroy: true, new_record: true do |a|
          a.input :first_name
          a.input :last_name
          a.input :dob, :start_year => 2000, label: "Date of birth"
          a.input :gender, :as => :select, :collection => ([["Male","male"], ["Female", "female"]])
          a.input :ethnicity_group, :as => :select, :collection => ([["Indian", "Indian"],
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
            ["Indonesian", "Indonesian"],
            ["Any other White background", "Other White background"],
            ["Any other ethnic group", "Other"]])
          a.input :address, hint: 'if same as parent leave blank'
          a.input :postcode, hint: 'if same as parent leave blank'
          a.input :status, :as => :select, :collection=> ([["Applied", "applied"], ["Enrolled", "enrolled"], ["Short list", "shortlist"], ["Waiting List", "waitinglist"]])
          a.input :type_id, :as => :select, collection: Type.all, lable: "Student Type"
          a.input :start_date
          a.input :end_date
          a.input :emergencyno_1, label: "Emergency number 1", :input_html => { :class => 'emergencyno_1' }
          # a.input :emergencyno_1, label: "Emergency number 1", :class => 'test'
          a.input :emergencyno_2, label: "Emergency number 2", :input_html => { :class => 'emergencyno_2' }
          a.input :emergencyno_3, label: "Emergency number 3", :input_html => { :class => 'emergencyno_3' }
          a.input :discount, hint: "If selected, a #{APP_CONFIG['discount']}% sibling discount will be applied."
          # a.inputs "Classrooms" do
          #   a.input :levels, :as => :check_boxes
          # end
          a.input :levels, label: "Classrooms", as: :check_boxes
        end
    end 
      f.actions
  end

# need to call member action for Activeadmin to call def method
  member_action :restore, :method=>:get do
    authorize! :restore, Parent
     @parent = Parent.with_deleted.find(params[:id])
     if @parent.deleted?
      @parent.restore(:recursive => true)
      redirect_to admin_parent_path(@parent), notice: 'Parent was successfully Restored.'
     else
      redirect_to admin_student_url, alert: 'You can not restore this parent'
     end
  end

  member_action :delete, :method=>:get do
    authorize! :delete, Parent
    @parent = Parent.with_deleted.find(params[:id])
    if @parent.deleted?
      @parent.really_destroy!
      redirect_to admin_archived_students_url, notice: 'Parent was successfully Deleted from the database.'
    else
      redirect_to admin_student_url, alert: 'You can not delete this parent'
    end
  end

  controller do


    def scoped_collection
      if current_user.role.eql?("Supervisor") || current_user.role.eql?("Teacher")
        if params[:action].eql?("index")
          if current_user.role.eql?("Teacher")              
            stu_ids = current_user.levels.collect(&:students).flatten.collect(&:id)
            ids = Student.where(id: stu_ids).collect(&:parent_id).compact
          else
            ids = current_user.type_students.collect(&:parent_id).compact              
          end
          Parent.where(id: ids).includes :students
        else
          super.includes :students
        end
      else
        super.includes :students
      end
    end
  end

end