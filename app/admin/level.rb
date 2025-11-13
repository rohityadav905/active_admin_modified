ActiveAdmin.register Level do
  config.comments = false
  menu :label => "Classrooms", priority: 6

  batch_action :destroy, confirm: "Are you sure you want to delete these classrooms?" do |ids|
    deleted_levels = 0
    undeleted_levels = []
    ids.each do |id|
      @level = Level.find(id)
      # if LevelsStudent.where(level_id:@level).present?
      if @level.students.present?
        undeleted_levels<<@level.name
      else
        @level.destroy
        deleted_levels = deleted_levels + 1
      end     
    end
     respond_to do |format|
      if undeleted_levels.present?
        if deleted_levels > 0
          flash[:alert] = "Can not delete '#{undeleted_levels.join(', ')}' because it has students assigned to it but have deleted #{deleted_levels} of classrooms"
        else
          flash[:error] = "Can not delete '#{undeleted_levels.join(', ')}' please move students first to another classrooms and try again"
        end  
        format.html { redirect_to admin_levels_path() }
      else
        format.html { redirect_to admin_levels_path(), notice: "Successfully Deleted #{deleted_levels} classrooms" }
      end
     end 
  end

  permit_params :name, :description, :teacher_id, :user_id, :classroom_type, :days

  filter :name
  filter :description
  filter :classroom_type, :as => :select, :collection=> ([["Weekdays", "weekdays"], ["Weekends", "weekends"]])
  filter :teacher
# config.filters = false

  action_item(:show, only: :show) do
    link_to "Print student list", admin_level_path(level,  format: "pdf")
  end

  action_item(only: :show) do
    form.render partial: 'print_attendence' ,:locals => {:level => level }
  end

  action_item(only: :show) do
    form.render partial: 'assign_classroom' ,:locals => {:level => level }
  end

  action_item(only: :show) do
    form.render partial: 'show_letter' ,:locals => {:level => level }
  end

  index :title => "Classroom" do
    selectable_column if can? :manage, Level
    column ("Name"), sortable: "name" do |level|
      link_to(level.name, admin_level_path(level))
    end 
    column :description
    column :teacher
    column ("Students count") {|level| level.students.count}
    column :classroom_type
    actions dropdown: true do |level|
      if current_user.admin? || level.user.eql?(current_user) || current_user.role.eql?("Teacher")
        item "Take Attendance", admin_level_path(level, :anchor => 'take-attendance')
        # item "Print Letter", letter_pdf_path(level:level, format: "pdf")
        # item "Show Letter's", show_letters_path(level:level)
      end
      item "Print Students List", admin_level_path(level, format: "pdf")
      item "Print Parents List", parent_list_admin_level_path(level, format: "pdf") if can? :manage, Level
    end
  end

  show :title => proc { |level| "#{level.name}"} do
    tabs do
      tab 'Classroom details' do
      	attributes_table do
          row ("Name") {|level| level.name}
          row :description
          row :teacher
          row :created_at
          row ("Students count") {|level| level.students.count}
          row :classroom_type
          row ("Days") {|level| level.days}
        end        
        active_admin_comments
      end    
      tab 'Take Attendance' do
    	 form.render :partial => "students"
      end
    end
  end

  form do |f|
    f.inputs "Classroom" do
      f.input :name
      f.input :description
      f.input :teacher_id, :as => :select, collection: Teacher.all
      f.input :user_id, :input_html => { :value => current_user.id }, as: :hidden
      f.input :classroom_type, :as => :select, :collection=> ([["Weekdays", "weekdays"], ["Weekends", "weekends"]]),:class => 'test'
      f.input :days, as: :check_boxes, collection: Date::DAYNAMES
      f.actions
    end
  end

  member_action :parent_list, :method => :get do
    authorize! :parent_list, Student
    @level = Level.find(params[:id])
    @students = @level.students
    respond_to do |format|
       # format.html
      format.pdf do
        pdf = ParentlevelPdf.new(@level, @students, view_context)
        send_data pdf.render, filename: "#{@level.name}_parent_list.pdf", type: "application/pdf",
        disposition: 'inline'
      end
    end
  end

  member_action :assign, :method => :get do
    @level = Level.find(params[:id])
  end

  member_action :merge_student, :method => :get do
    @level = Level.find(params[:id])
  end

  controller do
    # def new
    #   respond_to do |format|
    #    format.html { render :file => "/admin/levels/new_form.html.erb" }
    #   end
    # end

    def create
      if params[:level][:days].drop(1).present?
        if params[:level][:name].present?
         @level = Level.new(name:params[:level][:name],description:params[:level][:description],teacher_id:params[:level][:teacher_id],user_id:params[:level][:user_id],classroom_type:params[:level][:classroom_type],days:params[:level][:days])
         if @level.save
            flash[:notice] = "Level successfully created"
            redirect_to admin_level_path(@level)
         else
            flash[:error] = "Please fill in all the required fields"
            redirect_to new_admin_level_path
         end 
        else
          flash[:error] = "Please fill in all the required fields"
          redirect_to new_admin_level_path
        end  
      else
          flash[:error] = "Please fill in all the required fields"
          redirect_to new_admin_level_path
      end  
    end  

    def update
      if params[:level][:days].drop(1).present?
        @level = Level.find(params[:id])
        @level.update_attributes(name:params[:level][:name],description:params[:level][:description],teacher_id:params[:level][:teacher_id],user_id:params[:level][:user_id],classroom_type:params[:level][:classroom_type],days:params[:level][:days])      
        if @level.save
          flash[:notice] = "Classroom successfully updated"
          redirect_to admin_level_path(@level)
        else 
          flash[:error] = "Classroom not updated"
          redirect_to edit_admin_level_path(@level)
        end  
      else
        flash[:error] = "Please fill in all the required fields"
        redirect_to edit_admin_level_path(@level)
      end      
    end

    def scoped_collection
      if current_user.role.eql?("Teacher")
        if params[:action].eql?("index")
          ids = current_user.levels.includes :students
        else
          super.includes :students
        end
      else
        super.includes :students
      end
    end

    def show
      @level = Level.find(params[:id])
      respond_to do |format|
       format.html
         format.pdf do
          pdf = LevelPdf.new(@level, view_context)
          send_data pdf.render, filename: "Classroom List for #{@level.name}.pdf", type: "application/pdf",
          disposition: 'inline'
        end
      end
    end
  
    def destroy
      respond_to do |format|
        # if LevelsStudent.where(level_id:params[:id]).present?
        if Level.find(params[:id]).students.present?
          flash[:error] = "Can not delete, please move students first to another class and try again"
          format.html { redirect_to admin_levels_path() }
        else
          @level = Level.find(params[:id])
          @level.destroy
          format.html { redirect_to admin_levels_path(), notice: "classroom was successfully destroyed" }
        end  
      end  
    end  

  end

end

