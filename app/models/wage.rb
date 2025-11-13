class Wage < ActiveRecord::Base
  audited
  acts_as_paranoid
  belongs_to :teacher

  validates :amount, presence: true
  validates :teacher, presence: true
  validates :paid_on, presence: true
  validates :amount, :numericality => { :greater_than_or_equal_to => 0 }
end
