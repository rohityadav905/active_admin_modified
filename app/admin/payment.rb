ActiveAdmin.register Payment do
menu priority: 6
menu :parent => "Others"

config.remove_action_item(:new)
belongs_to :student, :optional => true
# See permitted parameters documentation:
permit_params :amount, :paid, :payment_type, :payment_for, :paid_on, :student_id, :receipt, :cheque, :payment_from, :payment_until, :payment_term, :notify, :updated_at, :book_number

 filter :student,
   collection: -> { student_list.where('status = ?', 'enrolled') },
   student_label: 'Student'
# filter :student, :as => :select, :collection => Student.where(status: 'enrolled').map { |student| ["#{student.first_name} #{student.last_name} - (#{student.dob})", student.id] }
filter :amount
filter :payment_from
filter :payment_until
filter :payment_type, :as => :select, :collection => ([["Cash","cash"], ["Cheque","cheque"],["Card", "card"], ["Direct debit","direct debit"]])
filter :payment_for, :as => :select, :collection => ([["Admin Fee","admin fee"], ["Fees", "fees"],["Books", "books"],["Bag", "bag"]])
filter :book_number, label: "Book No#"
filter :receipt, label: "Receipt No#"
filter :cheque, label: "Cheque No#"
filter :paid


  action_item(:show, only: :show, if: proc{ can? :manage, Payment}) do
      link_to "Print Receipt", admin_payment_path(payment,  format: "pdf")
  end

  scope :all do |payment|
    payment.includes(:student).where(:payment_for => "fees")
  end
  
  scope :expiring_this_week, :default => true do |payment|
    payment.includes(:student).where('payment_until > ? and payment_until <= ?', Date.today, 1.week.from_now.to_date)
   end

  scope :Next_Month do |payment|
    payment.includes(:student).where('payment_until > ? and payment_until < ?', Date.today, 1.month.from_now.to_date)
   end

  # scope :expiring_next_month do |payment|
  #   payment.where('payment_until > ? and payment_until < ?', Time.now, 12.week.from_now)
  # end

  # scope :late do |payment|
  #   payment.where('due_date < ?', Time.now)
  # end

  index do
    selectable_column if can? :manage, Payment
    column ("ID") { |payment| link_to(payment.id, admin_payment_path(payment))}
    column ("Name") { |payment| "#{payment.student.try(:first_name)} #{payment.student.try(:last_name)}"}
    # column ("Last Payment") {|payment| number_to_currency(payment.amount, unit: "£")}
    column "Payment Expires on", :payment_until
    column :book_number
    column :receipt
    actions dropdown: true do |payment|
    end
  end

  show :title => proc { |payment| "Payment ##{payment.id}" } do
    attributes_table do
      row ("Amount Paid") { |pay| number_to_currency(pay.amount, unit: "£")}
      row :payment_type
      row :payment_for
      if payment.receipt.present?
        row :book_number
        row :receipt
      end
      if payment.cheque.present?
        row :cheque
      end
      row :payment_term
      row :payment_from
      row :payment_until
      row :paid
    end
  end

  form do |f|
    f.inputs 'Details' do
      f.input :amount
      f.input :payment_type, :as => :select, :collection => ([["Cash","cash"], ["Cheque", "cheque"],["Card", "card"], ["Direct debit","direct debit"]])
      f.input :payment_for, :as => :select, :collection => ([["Admin Fee","admin fee"], ["Fees", "fees"],["Books", "books"],["Bag", "bag"]])
      f.input :payment_term, hint: 'How long is this payment for', :as => :select, :collection => ([[""],["Weekly","weekly"],["Monthly","monthly"], ["Quarterly","quarterly"], ["4 Months", "fourmonths"], ["6 Months", "sixmonths"], ["Yearly", "yearly"]])
      f.input :payment_from, hint: 'the payment end date will be worked out based on this date & what you select as payment term'
      f.input :payment_until, hint: 'set the expiry date for this payment'
      f.input :book_number, hint: 'enter the book no the receipt belong to'
      f.input :receipt, hint: 'enter the receipt no you are handing out'
      f.input :cheque, hint: 'enter the cheque number'
      f.input :paid
      f.input :notify, :as => :radio, hint: "If yes, an email receipt will be sent."
      f.actions
    end
  end

sidebar :student_information, only: :show do
  attributes_table_for payment.student do
    if payment.student.deleted?
      row("Name") {|student| "#{student.first_name} #{student.last_name} (DELETED)"}
    else
      row("Name") { |student| link_to("#{student.first_name} #{student.last_name}", admin_student_path(student))}
      row("Status") { |student| status_tag (student.status) }
      row("Parent Name") do |student|
    if student.parent.present?
      student.parent.name
    end
    # row("Parent Name") { |student| "#{student.parent.name} (DEL)" }
  end
end
end
end

controller do
  def create
    @student = Student.find(params[:student_id])
    if params[:payment][:payment_for]=='fees'
      if params[:payment][:amount].to_i > @student.outstanding_fee.to_i
        flash[:error] = "Amount being paid is more than the outstanding fee"
        redirect_to new_admin_student_payment_path(@student)
      else
        super
      end  
    else
      super
    end    
  end  
  def show
  @payment = Payment.find(params[:id])
    respond_to do |format|
     format.html
     format.pdf do
        pdf = PaymentPdf.new(@payment, view_context)
        send_data pdf.render, filename: "Payment #{@payment.id}.pdf", type: "application/pdf",
        disposition: 'inline'
      end
    end
  end
end
# need to call member action for Activeadmin to call def method
  member_action :restore, :method=>:get do
    authorize! :restore, Payment
      @payment = Payment.with_deleted.find(params[:id])
        if @payment.deleted?
          @payment.restore(:recursive => true)
          redirect_to admin_payment_path(@payment), notice: 'Payment was successfully Restored.'
        else
          redirect_to admin_payment_url, alert: 'You can not restore this Payment'
        end
  end

end