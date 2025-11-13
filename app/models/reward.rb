class Reward < ActiveRecord::Base
	audited 
	belongs_to :student
	belongs_to :teacher

	validates :compliment, :student_id,presence: true

	# scope :up_vote, -> { where("vote =? ",  1).group_by(&:student) }
	# scope :down_vote, -> { where("vote =?",  0).group_by(&:student) }
	

	# scope :up_vote, -> { where("month(created_at) = ? && year(created_at) = ? && vote = ?", Time.now.month,Time.now.year,true) }
	# scope :down_vote, -> { where("month(created_at) = ? && year(created_at) = ? && vote = ?", Time.now.month,Time.now.year,false) }

	start_date = Date.today.at_beginning_of_month
	end_date = Date.today.at_end_of_month
	
	scope :up_vote, -> { where("DATE(created_at) BETWEEN ? AND ? && vote = ?", start_date,end_date,true) }
	scope :down_vote, -> { where("DATE(created_at) BETWEEN ? AND ? && vote = ?", start_date,end_date,false) }
	scope :highest_vote, -> { up_vote.group_by(&:student).sort_by{|k,v| v.count}.last[0].full_name }
	
end