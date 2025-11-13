class LevelsController < ApplicationController


	def student_register
    @level = Level.find_by_id(params[:classroom_id])
    respond_to do |format|
    	format.js { render :file => "/admin/levels/student_register.js.erb" }
    end
  end

	def get_values
		condition,unmoved_students = Level.bulk_move(params)
		respond_to do |format|
			if params[:level2_students][0].empty?
				format.html { redirect_to admin_level_path(params[:left_Class]), alert: "You have not selected any students to move" }
			else
				if condition
					if unmoved_students[0].nil?
					  format.html { redirect_to admin_level_path(params[:left_Class]), notice: "All Students Were Successfully Moved" }
					else
					  format.html { redirect_to admin_level_path(params[:left_Class]), notice: "All Students Were Successfully Moved But '#{unmoved_students.join(', ')}' are already in '#{Level.find(params[:right_class]).name}' so can not be moved" }
					end	
				else	
					format.html { redirect_to admin_level_path(params[:left_Class]), alert: "Can not move '#{unmoved_students.join(', ')}' because they already exist in '#{Level.find(params[:right_class]).name}'" }
				end	
			end	
		end
	end	

end
