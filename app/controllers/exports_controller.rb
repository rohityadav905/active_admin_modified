class ExportsController < ApplicationController

	def get_student_details
		@type = params[:type]
		students = Student.all
		parents = Parent.all
		teachers = Teacher.all
		if (@type == "Student")
      student_csv = export_student_csv(students)
      session[:student_csv] = (Time.now + 10*60).strftime("%r")
    	ExportMailer.send_csv_file(student_csv, @type).deliver_now
   	elsif (@type == "Parent")
      parent_csv = export_parent_csv(parents)
      session[:parent_csv] = (Time.now + 10*60).strftime("%r")
   		ExportMailer.send_csv_file(parent_csv, @type).deliver_now
   	elsif (@type == "Teacher")
      teacher_csv = export_teacher_csv(teachers)
      session[:teacher_csv] = (Time.now + 10*60).strftime("%r")
   		ExportMailer.send_csv_file(teacher_csv, @type).deliver_now
   	end
    respond_to do |format|
      format.html { redirect_to :back, notice: "Your job has been submitted. You will receive an email with a download link shortly." }
    end
 	end

 	private

 	def export_student_csv(students)
 		attributes = %w{id first_name last_name name email dob gender address postcode status start_date end_date created_at updated_at parent level ethnicity_group deleted_at school_name special_needs specialneeds_notes pickup_dropoff is_disabled doctors_name disabilities_note outstanding_fee student_ref type classroom emergencyno_1 emergencyno_2 emergencyno_3 user discount mobile}
 		CSV.generate(headers: true) do |csv|
      csv << attributes
      students.each do |student|
        type = student.type.present? ? student.type.name : ""
        level =  student.levels.collect(&:name)
        # student.level_id.present? ? Level.where(id: student.level_id)[0].present? ? Level.where(id: student.level_id)[0].name : "" : ""
        # user = student.user.present? ? student.user.email : ""
        user = student.user_id.present? ? User.where(id: student.user_id)[0].present? ? User.where(id: student.user_id)[0].email : "" : ""
        parent = student.parent.present? ? student.parent.name : ""
      	csv <<  [student.id, student.first_name, student.last_name, student.name, student.email, student.dob, student.gender, student.address, student.postcode, student.status, student.start_date, student.end_date, student.created_at, student.updated_at, parent, level, student.ethnicity_group, student.deleted_at, student.school_name, student.special_needs, student.specialneeds_notes, student.pickup_dropoff, student.is_disabled, student.doctors_name, student.disabilities_note, student.outstanding_fee, student.student_ref, type, level, student.emergencyno_1, student.emergencyno_2, student.emergencyno_3, user, student.discount, student.mobile]
      end
    end
 	end

 	def export_parent_csv(parents)
 		attributes = %w{id name address postcode home_phone mobile email relationship created_at updated_at deleted_at  students_count user latitude longitude country city}
 		CSV.generate(headers: true) do |csv|
      csv << attributes
      parents.each do |parent|
        user = parent.user_id.present? ? User.where(id: parent.user_id)[0].present? ? User.where(id: parent.user_id)[0].email : "" : ""
      	csv <<  [parent.id, parent.name, parent.address, parent.postcode, parent.home_phone, parent.mobile, parent.email, parent.relationship, parent.created_at, parent.updated_at, parent.deleted_at, parent.students_count, user, parent.latitude, parent.longitude, parent.country, parent.city]
      end
    end
 	end

 	def export_teacher_csv(teachers)
 		attributes = %w{id address postcode contact email created_at updated_at crb_checked crb_checked_on deleted_at dbs_ref emergencyno_1 emergencyno_2 emergencyno_3 user special_needs specialneeds_notes is_disabled disabilities_note doctors_name gender dob marital_status nationality NI_number employee_number job_title salary start_date working_hours contract_type leaving_date city}
 		CSV.generate(headers: true) do |csv|
      csv << attributes
      teachers.each do |teacher|
        user = teacher.user_id.present? ? User.where(id: teacher.user_id)[0].present? ? User.where(id: teacher.user_id)[0].email : "" : ""
      	csv <<  [teacher.id, teacher.address, teacher.postcode, teacher.contact, teacher.email, teacher.created_at, teacher.updated_at, teacher.crb_checked, teacher.crb_checked_on, teacher.deleted_at, teacher.dbs_ref, teacher.emergencyno_1, teacher.emergencyno_2, teacher.emergencyno_3, user, teacher.special_needs, teacher.specialneeds_notes, teacher.is_disabled, teacher.disabilities_note, teacher.doctors_name, teacher.gender, teacher.dob, teacher.marital_status, teacher.nationality, teacher.NI_number, teacher.employee_number, teacher.job_title, teacher.salary, teacher.start_date, teacher.working_hours, teacher.contract_type, teacher.leaving_date, teacher.city]
      end
    end
 	end
end