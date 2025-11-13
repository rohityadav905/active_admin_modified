class PaymentReportsController < ApplicationController
  before_filter :find_level
	def level_students_payment_report		
		@students = params[:level_id].present? ? @level.students : []
  end

  def student_payment_report
  	if params[:level_id].present?
      if params[:student_id].eql?("all")        
        @students = @level.students
      else
        @students = Student.find_by_id(params[:student_id])
      end
    else
      @students = []
    end
  end

  def student_outstanding_payment
    # if params[:level_id].blank?
    #   @students = Student.all.map{|st| st if !st.outstanding_fee.nil? && !st.payments.payment_for_fee.present?}.compact
    # else      
    #   @students = @level.students
    # end
    # @students = Student.where(id: @students).min_fee_students(params[:min]) if params[:min].present?
    # @students = @students.max_fee_students(params[:max]) if params[:max].present?
    # @students = Student.where(id: @students).paginate(:page => params[:page], :per_page => 20)
  end

  def classroom_payment_report_pdf
   
    @level = Level.find_by_id(params[:level_id])

    if params[:level_id].present?
      if params[:student_id].eql?("all") || params[:student_id].nil?
        @students = @level.students
      else
        @students = Student.find_by_id(params[:student_id])
      end
    else
      @students = params[:level_id].present? ? @level.students : []
    end
    
    date_from = APP_CONFIG["yearstartday"].start_year.to_date
    date_to = APP_CONFIG["yearendday"].end_year.to_date
    date_range = date_from..date_to
    @months = date_range.map {|d| Date.new(d.year, d.month, 1) }.uniq
    
    respond_to do |format|
      format.pdf do
        pdf = ClassroomPaymentReportPdf.new(@students,@months, view_context)
        send_data pdf.render, filename: "Demo User.pdf", type: "application/pdf",
        disposition: 'inline'
      end
    end
  end

  def outstanding_payement_report_pdf 
    if request.url.split('&').size.eql?(1)
        @students = []
    elsif params[:level_id].blank?
      @students = Student.all.map{|st| st if !st.outstanding_fee.nil? && !st.payments.payment_for_fee.present?}.compact
    elsif
      @level = Level.find_by_id(params[:level_id])
      @students = @level.students
    end
    @students = Student.where(id: @students)
    @students = @students.min_fee_students(params[:min]) if params[:min].present?
    @students = @students.max_fee_students(params[:max]) if params[:max].present?

    respond_to do |format|
      format.pdf do
        pdf = OutstandingPaymentPdf.new(@students,view_context)
        send_data pdf.render, filename: "OutstandingPayment.pdf", type: "application/pdf",
        disposition: 'inline'
      end
    end
  end

  def student_payment_report_pdf
    if params[:startdate].present?
      @start_date = params[:startdate].to_date
    else
      @start_date = APP_CONFIG["yearstartday"].start_year.to_date
    end

    if params[:enddate].present?
      @end_date = params[:enddate].to_date
    else
      @end_date = Date.today
    end

    @rec_payments= Payment.where(:paid_on => APP_CONFIG["yearstartday"].start_year.to_date..Date.today, payment_for: "fees")
    @payments= Payment.where(:paid_on => @start_date..@end_date, payment_for: "fees")

    if params[:payment_for].present?
      @payments = @payments.where(payment_for: params[:payment_for])
    end

    if params[:payment_type].present?
      @payments = @payments.where(payment_type: params[:payment_type])
    end
    @payments = @payments.paginate(:page => params[:page], :per_page => 30)

    @payment_level = []      
    @levels=Level.all
    @levels.each do |level|
      @payment_level << level.students.collect{|col| col.payments}.flatten
    end
   
    @level_pay = @payment_level.flatten
    @students= []
    
    respond_to do |format|
      format.pdf do
        pdf = StudentPaymentReportPdf.new(@students,@payments,@rec_payments ,view_context)
        send_data pdf.render, filename: "StudentPayment.pdf", type: "application/pdf",
        disposition: 'inline'
      end
    end
  end

  def event_calender
    render json: KeyEvent.calender_all
  end


  private
  
  def find_level
    @level = Level.find_by_id(params[:level_id])
  end
end
