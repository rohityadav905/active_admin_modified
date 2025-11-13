class Payment < ActiveRecord::Base
  acts_as_paranoid
  audited

  has_associated_audits

  belongs_to :student

  validates :amount, presence: true
  validates :payment_for, presence: true
  validates :payment_type, presence: true
  validates :payment_from, presence: true, if: :check_fee
  validates :payment_term, presence: true, if: :check_fee, on: :create
  validates :payment_from, presence: true, if: :check_fee
  validates :amount, :numericality => { :greater_than_or_equal_to => 0 }
  # validates :payment_until, presence: true, if: :check_fee

 attr_accessor :notify

  before_create :set_paid_on_now
  after_create :update_fee
  after_create :send_email_receipt

  before_create :pay_terms
 
  after_update :update_payment

  scope :payment_for_fee, -> {where(payment_for: "fees")}


# def check_if_amount_changed
#   self.amount_changed?
# end

  def update_fee
    if self.payment_for == 'fees'
    # puts self.student.outstanding_fee
    fee = self.student.outstanding_fee  - self.amount.to_f
    self.student.update_attributes(outstanding_fee: fee )
    end
  end

def update_payment
  if self.payment_for == 'fees'
    if self.amount_changed?
      if self.amount_was > self.amount 
         fee = self.student.outstanding_fee + (self.amount_was - self.amount.to_f) 
         self.student.update_attributes(outstanding_fee: fee )
       elsif  self.amount_was < self.amount
         fee = self.student.outstanding_fee - (self.amount.to_f - self.amount_was) 
         self.student.update_attributes(outstanding_fee: fee )
       end
    end
  end
end


  def set_paid_on_now
    self.paid_on = Date.today
  end

  def check_fee
    self.payment_for == "fees"
   end

  def student
    Student.unscoped {super}
  end

  def pay_terms
    terms = self.payment_term
    if terms == 'weekly'
      self.payment_until = self.payment_from.next_week
    elsif terms == 'monthly'
      self.payment_until = self.payment_from.next_month
    elsif terms == 'quarterly'
      # self.payment_until = self.payment_from.end_of_quarter
      self.payment_until = self.payment_from+3.month
    elsif terms == 'fourmonths'
      self.payment_until = self.payment_from+4.month
    elsif terms == 'sixmonths'
      self.payment_until = self.payment_from+6.month
    elsif terms == 'yearly' 
      d = Date.today.next_year
      if self.payment_from > d.beginning_of_year
      self.payment_until = Date.strptime(APP_CONFIG['yearendday'], "%d-%m")
    else
      self.payment_until = Date.strptime(APP_CONFIG['yearendday'], "%d-%m").next_year
    end
    end 
  end

  def should_validate?
    new_record? || payment_term.present?
  end


  def send_email_receipt 
    if self.notify == 'true' && self.student.parent.present? && self.student.parent.email.present?
    ParentMailer.send_receipt(self).deliver_now
    elsif self.notify == 'true' && self.student.email.present?
      StudentMailer.send_receipt(self).deliver_now
    end
  end
  
end