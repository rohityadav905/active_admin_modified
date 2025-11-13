ActiveAdmin.register Attendance do
  menu priority: 4
  menu :parent => "Others"

  # belongs_to :student, :optional => true

  permit_params :attendance_date, :present, :level_id, :reason, :student_id, :late, :absent_reason


  filter :student,
    collection: -> { student_list.where('status = ?', 'enrolled') },
    student_label: 'Student'
  filter :level,
    collection: -> {Level.all.order('name ASC')},
    label: 'Classrooms'
  filter :present
  filter :attendance_date

  scope :all

  scope :present, :default => true do |attendance|
    attendance.where('attendance_date = ? and present = ?', Date.today, "Present")
  end

  scope :absent do |attendance|
    attendance.where('attendance_date = ? and present = ?', Date.today, "Absent")
  end

  index do
    selectable_column if can? :manage, Attendance
    column :attendance_date
    column :present
    column :reason
    column :absent_reason      
    column ("Student") do |s|
      link_to "#{s.student.first_name.capitalize} #{s.student.last_name.capitalize}", admin_student_path(s.student)
    end
    column ("Classroom") do |s|
      s.student.levels.first.try(:name)
    end
    actions dropdown: true
  end

  show :title =>  proc { |attendance| "Attendance ##{attendance.id}"} do
    attributes_table do
      row :attendance_date
      row :present
      row :reason
      row :absent_reason
    end
    active_admin_comments
  end

  form do |f|
    f.inputs 'Parent Details' do
      f.input :present, :as => :select, :collection => ["Present", "Absent", "Late"]
      f.input :reason
      f.input :absent_reason
      f.input :attendance_date
      f.input :student_id, :as => :select, :collection => Student.all.map{ |student| ["#{student.display_name}", student.id] }
      f.input :level_id, :as => :select, :collection => Level.all.map{ |level| ["#{level.name}", level.id] }, label: 'Classroom'
      f.actions
    end
  end

  sidebar :student_details, only: :show do
    attributes_table_for attendance.student do
      row ("Name") { link_to "#{attendance.student.first_name} #{attendance.student.last_name}", admin_student_path(attendance.student)}
    end
  end

  controller do
    def scoped_collection
      super.includes :student, :level
    end

#   def new
#   @attendance = Attendance.new
#   @level = Level.find(params[:level_id])
#   @student = @level.students.each do |s|
#      @attendance.@student << Attendance.new(:student => s)
#    end

#   respond_to do |format|
#     format.html
#   end
# end

    def to_boolean str
      str == "true"
    end

    def create
      event_holidays = []
      Event.all.each do |event|
        if KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holiday".downcase) : nil || KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holidays".downcase) : nil
          between = (event.start_date..event.end_date).map { |d| d.strftime("%Y-%m-%d") }      
          between.each do |between|
            event_holidays << between
          end
        end
      end
      if params["attendances"]
        params["attendances"].each do |key, value|       
          @student = Student.find(key.to_i)
          @student.attendances.create!(present: value[:present],absent_reason: value[:absent_reason], reason: value[:reason], attendance_date: Date.today, level_id: params[:level_id].to_i)        
        end
        redirect_to admin_levels_url, notice: 'Attendance was successfully created.' 
      elsif params[:attendance]
        today_day = params[:attendance][:attendance_date].to_date
        @level = Level.find(params[:attendance][:level_id])      
        date = Date.civil(today_day.year,today_day.month,today_day.day)
        if @level.students.pluck(:id).include?(params[:attendance][:student_id].to_i)
          if @level.classroom_type == "weekends"
            if (@level.days).include?(Date::DAYNAMES[today_day.wday])
              if (event_holidays.include?today_day.to_s)||( Holidays.on(date, :gb).present?)
                redirect_to :back, alert: "Attendance for this classroom can not be taken on holiday"
              else
                @attendance = Attendance.new(attendance_params)
                if @attendance.save
                  redirect_to new_admin_attendance_url, notice: 'Attendance was successfully created.'
                else
                  super
                end
              end  
            else
              redirect_to :back, alert: "Attendance for this classroom can only be taken on the following days #{@level.days.drop(1)}"
            end  
          else
            if (@level.days).include?(Date::DAYNAMES[today_day.wday])
              if (event_holidays.include?today_day.to_s)||( Holidays.on(date, :gb).present?)
                redirect_to :back, alert: "Attendance for this classroom can not be taken on holiday"
              else
                @attendance = Attendance.new(attendance_params)
                if @attendance.save
                  redirect_to new_admin_attendance_url, notice: 'Attendance was successfully created.'
                else
                  super
                end
              end  
            else  
              redirect_to :back, alert: "Attendance for this classroom can only be taken on the following days #{@level.days.drop(1)}"
            end
          end  
        else
          redirect_to :back, alert: 'This student not belongs to selected classroom'
        end    
      else
        redirect_to :back, alert: 'Something went wrong.'
      end
    end
    def update
      event_holidays = []
      Event.all.each do |event|
        if KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holiday".downcase) : nil || KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holidays".downcase) : nil
          between = (event.start_date..event.end_date).map { |d| d.strftime("%Y-%m-%d") }      
          between.each do |between|
            event_holidays << between
          end
        end
      end
      today_day = params[:attendance][:attendance_date].to_date
      @level = Level.find(params[:attendance][:level_id])      
      date = Date.civil(today_day.year,today_day.month,today_day.day)
      if @level.students.pluck(:id).include?(params[:attendance][:student_id].to_i)
        if @level.classroom_type == "weekends"
          if (@level.days).include?(Date::DAYNAMES[today_day.wday])
            if (event_holidays.include?today_day.to_s)||( Holidays.on(date, :gb).present?)
              redirect_to :back, alert: "Attendance for this classroom can not be taken on the holiday"
            else  
              super
            end    
          else
            redirect_to :back, alert: "Attendance for this classroom can only be taken on the following days #{@level.days.drop(1)}"
          end  
        else
          if (@level.days).include?(Date::DAYNAMES[today_day.wday])
            if (event_holidays.include?today_day.to_s)||( Holidays.on(date, :gb).present?)
              redirect_to :back, alert: "Attendance for this classroom can not be taken on the holiday"
            else
              super
            end  
          else  
            redirect_to :back, alert: "Attendance for this classroom can only be taken on the following days #{@level.days.drop(1)}"
          end
        end  
      else
        redirect_to :back, alert: 'This student not belongs to selected classroom'
      end    
    end  
    def attendance_params
      params.require(:attendance).permit(:present, :late, :attendance_date, :student_id, :id, :level_id, :reason, :absent_reason)
    end
  end

end
