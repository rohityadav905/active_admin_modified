class Student < ActiveRecord::Base
	acts_as_paranoid
	audited 
  has_associated_audits
	belongs_to :parent, counter_cache: true
  belongs_to :user, foreign_key: :type_id
  has_many :rewards
  has_many :LevelsStudent
	has_many :levels, through: :LevelsStudent,counter_cache: true
  # belongs_to :level, counter_cache: true
	belongs_to :type, counter_cache: true
	has_many :payments, :dependent => :destroy
	has_many :attendances, :dependent => :destroy
	has_many :incidents, :dependent => :destroy

	accepts_nested_attributes_for :payments, :allow_destroy => true
  accepts_nested_attributes_for :attendances
  accepts_nested_attributes_for :levels, :allow_destroy => true

	validates :first_name, presence: true
	validates :last_name, presence: true
	validates :dob, presence: true
	validates :gender, presence: true
	validates :status, presence: true
	validates :type_id, presence: true, unless: Proc.new { |a| a.status != 'enrolled'}
	# before_save :set_outstanding_balance
  before_create :set_outstanding_balance
  before_create :copy_parent_address
  before_update :set_outstanding_balance, :update_name
  before_create :update_name
  scope :min_fee_students, lambda {|fee| where("outstanding_fee >= ?", fee )}
  scope :discount_students, -> {where(discount: true )}
  scope :max_fee_students, lambda {|fee| where("outstanding_fee <= ?", fee )}

  # attr_accessor :discount
  include ModifyDates
  def set_outstanding_balance
  	if self.status == 'enrolled' && self.outstanding_fee.nil? && self.start_date.present?
    	year_end_month = Date.strptime(APP_CONFIG['yearendday'], "%d-%m").month.to_i
    	start_month = self.start_date.month.to_i
      fee = self.type.fee.to_f
    	chargeable_months = 0
    	 if start_month <= year_end_month
    	 	chargeable_months = (year_end_month-start_month)+1 #+1 as we want to include current month
    	 else
    	 	chargeable_months = (year_end_month-start_month)+12+1 #+1 as we want to include current month
    	 end
#---------Set Outstanding Fee On Basic Of Type Selection------------
      if self.type.payment_terms == 'monthly'
        if self.discount.present?
          discountprice = (fee*APP_CONFIG['discount']/100)
          self.outstanding_fee = fee - discountprice
        else  
          self.outstanding_fee = fee
        end  
      elsif self.type.payment_terms == 'quarterly'
        if self.discount.present?
          discountprice = (fee*APP_CONFIG['discount']/100)
          calculated_fee = (fee-((fee/3)*((self.start_date-self.start_date.beginning_of_quarter_and_half_year(3)).day/1.month).to_i).abs).abs
          self.outstanding_fee = calculated_fee - discountprice
        else  
          self.outstanding_fee = (fee-((fee/3)*((self.start_date-self.start_date.beginning_of_quarter_and_half_year(3)).day/1.month).to_i).abs).abs
        end
      elsif self.type.payment_terms == 'half-yearly'
        if self.discount.present?
          discountprice = (fee*APP_CONFIG['discount']/100)
          calculated_fee = (fee-((fee/6)*((self.start_date-self.start_date.beginning_of_quarter_and_half_year(6)).day/1.month).to_i).abs).abs
          self.outstanding_fee = calculated_fee - discountprice
        else
          self.outstanding_fee = (fee-((fee/6)*((self.start_date-self.start_date.beginning_of_quarter_and_half_year(6)).day/1.month).to_i).abs).abs
        end  
      else
        if self.discount.present?
          discountprice = (self.type.fee.to_f*APP_CONFIG['discount']/100)
          self.outstanding_fee = (self.type.fee.to_f/12)*chargeable_months - discountprice
        else
          self.outstanding_fee = (self.type.fee.to_f/12)*chargeable_months
        end
      end  
#------------------------------------------------
    end
  end

  def display_name
    "#{self.first_name} #{self.last_name} (#{self.levels.first.try(:name)})"
  end

  def full_name
    "#{self.first_name} #{self.last_name}"
  end

  def monthly_attendance 
    from = Date.today.at_beginning_of_month
    to = Date.today.at_end_of_month
    present = self.attendances.group('date(attendance_date)').where(present: true, attendance_date: from..to).count(:present).count
    total = self.attendances.group('date(attendance_date)').where(attendance_date: from .. to).count(:present).count
    if total > 0
      pre = "#{(present.to_f/total.to_f*100).round}%"
    else
      "0%"
    end
  end

  def last_monthly_attendance 
    from = Date.today.last_month.at_beginning_of_month
    to = Date.today.last_month.at_end_of_month
    present = self.attendances.group('date(attendance_date)').where(present: true, attendance_date: from..to).count(:present).count
    total = self.attendances.group('date(attendance_date)').where(attendance_date: from .. to).count(:present).count
    if total > 0
      pre = "#{(present.to_f/total.to_f*100).round}%"
    else
      "0%"
    end
  end

  def overall_attendance 
    present = self.attendances.where(present: true).count
    total = self.attendances.count
    if total > 0
      pre = "#{(present.to_f/total.to_f*100).round}%"
    else
      "0%"
    end
  end

  def yearly_attendance 
    from = Date.today.at_beginning_of_year
    to = Date.today.at_end_of_year
    present = self.attendances.group('date(attendance_date)').where(present: true, attendance_date: from..to).count(:present).count
    total = self.attendances.group('date(attendance_date)').where(attendance_date: from .. to).count(:present).count
    if total > 0
    pre = "#{(present.to_f/total.to_f*100).round}%"
    else
     "0%"
    end      
  end

  def student_age
    ((Date.today - self.dob).to_i / 365.25).to_i
  end
  			
  # after_save :send_email_enrolled

  # def send_email_enrolled
  # 	# if APP_CONFIG['sendenrolledemail']
  # 	if self.status == 'enrolled'
  # 		ParentMailer.enrolled_email(self.parent.email).deliver_now
  # 	end
  # end

  def copy_parent_address
    if self.address.blank? && self.parent.present?
      self.address = self.parent.address
      self.postcode = self.parent.postcode
    end  
  end

  def parent
  	Parent.unscoped {super}
  end

  def update_name
    self.name = "#{self.first_name} #{self.last_name}"
  end
end
