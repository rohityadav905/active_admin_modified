ActiveAdmin.register Incident do
    menu priority: 5
    menu :parent => "Others"

    config.remove_action_item(:new)
belongs_to :student, :optional => true 

permit_params :entry_no, :description, :incident_type, :incident_date, :user_id, :place_of_incident, :action_taken, :first_aid, :concerned_notes, :reported_by, :student_id

 filter :student,
   collection: -> { student_list.where('status = ?', 'enrolled') },
   student_label: 'Student'
# filter :student, :as => :select, :collection => Student.includes(:level).where(status: 'enrolled').map { |student| ["#{student.first_name} #{student.last_name}", student.id] }
filter :entry_no
filter :incident_date
filter :incident_type, :as => :select, :collection => ([["Racial","Racial"],
            ["Child Protection Concern","Child Protection Concern"],
            ["Trip or Fall", "Trip or Fall"],
            ["Attendace","Attendace"],
            ["Bullying", "Bullying"],
            ["Health Concern", "Health Concern"],
            ["Behaviour", "Behaviour"],
            ["Other","Other"]])

  action_item(:show, only: :show) do
      link_to "Print Report", admin_incident_path(incident,  format: "pdf")
  end

index do
    selectable_column if can? :manage, Incident
	column :id
	column ("Description") { |incident| truncate(incident.description, omision: "....", length: 100) }
	column :incident_type
	column :incident_date
	column "Student Name" do |i|
        if i.student.present?
        "#{i.student.first_name} #{i.student.last_name}"
        end
    end
    actions dropdown: true
 end

 show :title => proc { |incident| "Incident ##{incident.id}" } do
    attributes_table do
    row :entry_no
    row :description
    row :place_of_incident
    row :incident_type
    row :incident_date
    row :action_taken
    row :first_aid
    row :concerned_notes
    row :reported_by
    end
 end

  form do |f|
      f.inputs 'Incident Details' do
        f.input :entry_no
        f.input :description, :label => "description of incident/concern (inc equipments, what was said & by whom)"
        f.input :place_of_incident, :label => "Place of incident (in wudu area, stairs etc)"
        f.input :incident_type, :as => :select, :collection => ([["Racial","Racial"],
        	["Child Protection Concern","Child Protection Concern"],
        	["Trip or Fall", "Trip or Fall"],
        	["Attendace","Attendace"],
        	["Bullying", "Bullying"],
        	["Health Concern", "Health Concern"],
        	["Behaviour", "Behaviour"],
        	["Other","Other"]])
        f.input :incident_date, as: :date_time_picker, hint: 'When did the incident took place'
        f.input :action_taken, hint: 'List any actions that was taken'
        f.input :first_aid, :label => "First aid given"
        f.input :concerned_notes, :label => "Names of staff / pupils concerned (inc Teacher)"
        f.input :reported_by, hint: 'Who was the incident reported by'
        f.input :student_id, :as => :select, :collection => student_list.map{ |student| ["#{student.display_name}", student.id] }
        f.input :user_id, :input_html => { :value => current_user.id }, as: :hidden
        f.actions
    end
        end

sidebar :Student_Details, only: :show do
    attributes_table_for incident.student do
        row :first_name
        row :last_name
    end
end

  controller do
    def scoped_collection
      if current_user.role.eql?("Teacher") || current_user.role.eql?("Supervisor")
        if params[:action].eql?("index")
          current_user.incidents.includes :student
        else
          super.includes :student
        end
      else
        super.includes :student
      end
    end

		def show
		  @incident = Incident.find(params[:id])
		    respond_to do |format|		    
		   	if current_user.admin? || @incident.user.eql?(current_user)
					format.html
					format.pdf do
					  pdf = IncidentPdf.new(@incident, view_context)
		        send_data pdf.render, filename: "Incident #{@incident.id}.pdf", type: "application/pdf",
		        disposition: 'inline'
		      end
		    else
		    	format.html { redirect_to root_url, alert: "You are not authorized to perform this action." }
		    	format.pdf  { redirect_to root_url, alert: "You are not authorized to perform this action." }
		    end
	    end
	  end

	end

end
