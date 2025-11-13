module ActiveAdmin
  module IncidentsHelper
    def student_list
    	if current_user.role.eql?("Supervisor")
    		current_user.type_students
    	elsif current_user.role.eql?("Teacher")
    		ids = current_user.levels.collect(&:students).flatten.collect(&:id)
            Student.where(id: ids)
    	else
    		Student.all
    	end
    end
    def incident_list
        if current_user.admin?
            Incident.all
        else
            current_user.incidents
        end
    end
  end
end