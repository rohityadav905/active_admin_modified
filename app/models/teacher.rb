class Teacher < ActiveRecord::Base
	acts_as_paranoid
    audited 
	has_one :level
	has_many :rewards
	has_many :wages, :dependent => :destroy

	validates :name, presence: true
	validates :email, presence: true
	validates_format_of :email, with: /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i, on: :create
	validates :contact, presence: true

	def full_address
    	[address, city, postcode].compact.join(', ')
    end

    def teacher_age
    ((Date.today - self.dob).to_i / 365.25).to_i
    end
end
