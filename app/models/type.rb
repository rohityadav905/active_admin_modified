class Type < ActiveRecord::Base
	audited 
	has_many :students

	validates :name, presence: true, uniqueness: true
	validates :fee, presence: true
	validates :payment_terms, presence: true


	def display_name
		"#{self.name}"
	end
end
