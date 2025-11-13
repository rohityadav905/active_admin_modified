class User < ActiveRecord::Base
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  audited only: [:email,:admin,:role],:dependent => :destroy
  devise :database_authenticatable,
         :recoverable, :rememberable, :trackable, :validatable, :lockable,
         :timeoutable, :timeout_in => 30.minutes

         has_many :students
         has_many :incidents
         has_many :type_students, class_name: "Student", primary_key: "type_id", foreign_key: "type_id"
         # has_many :levels
         has_and_belongs_to_many :levels
         accepts_nested_attributes_for :levels, :allow_destroy => true

         validates :username, presence: true, uniqueness: true


	def self.total_dates m, y
    # debugger
    y = y.zero? ? Date.today.strftime("%Y").to_i : y
		total_dates = []
		days = Time.days_in_month(m, y)
		1.upto(days) do |d|
			total_dates<< {"#{d}" =>DateTime.parse("#{d}-#{m}-#{y}").strftime("%a")} rescue nil?
		end
		total_dates
	end
end