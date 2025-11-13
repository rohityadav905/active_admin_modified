class Attendance < ActiveRecord::Base
	acts_as_paranoid

	belongs_to :student
	belongs_to :level

	validates :student_id, presence: true
	validates :level_id, presence: true
	validates :attendance_date, presence: true
	validates :present, presence: true


	def student
		Student.unscoped {super}
	end

end
