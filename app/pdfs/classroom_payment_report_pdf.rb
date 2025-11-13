class ClassroomPaymentReportPdf < Prawn::Document
     
  def initialize(students, month, view)
    super(top_margin: 50,:page_layout => :landscape)
    @students = students
    @months = month
    @view = view
    text "#{APP_CONFIG['name']}", size: 30, style: :bold
    text "#{APP_CONFIG['address']}, #{APP_CONFIG['postcode']} | #{APP_CONFIG['tel']} | #{APP_CONFIG['fromemail']}", size: 10, style: :bold
    move_down 20
    text "Printed on: #{Time.now.to_formatted_s(:long)}", size: 10
    move_down 20
    # text "Payment Dashboard", size: 15, style: :bold
    move_down 10
    text "Payment Report by Classrooms", size: 20, style: :bold
    move_down 10
    payment_list 
  end


  def payment_list
    @total_amount = 0
    @month=[]
    move_down 10
    title = [["Student"]]
    @months.each {|p| title[0] << p.strftime("%b-%Y")}


    title[0] << "Total"
    title[0] << "Discount"
    title[0] << "Remaining"
     table title, :cell_style => { :size => 10 ,:align => :center}, :column_widths => { 0 => 65, 1 =>40,2 =>40,3 =>40,4 =>40,5 =>40,6 =>40,7 =>40,8 =>40,9 =>40,10 =>40,11 =>40,12 =>40, 13 => 50, 14 => 60, 15 => 65}  do
      row(0).font_style = :bold
      # self.header = true
      self.row_colors = ["DDDDDD"]
    end

    @amount=[]
    [@students].flatten.each do |student| 
      date_from = APP_CONFIG["yearstartday"].start_year.to_date
      date_to = APP_CONFIG["yearendday"].end_year.to_date
      date_range = date_from..date_to
      months = date_range.map {|d| Date.new(d.year, d.month, 1) }.uniq  
      payments = student.payments.payment_for_fee
      
      @months.each do |month|
        amount =  payments.where("month(paid_on) = ? && year(paid_on) = ?", month.month, month.year).collect(&:amount).sum.to_i
        @amount <<  amount
        @total_amount = @total_amount + amount
      end
      amount= [[student.full_name]]
      @amount.last(12).each {|a| amount [0] << a}
      amount[0] << payments.collect(&:amount).sum.to_i
      amount[0] << ((student.type.fee.to_f/APP_CONFIG["discount"]) rescue 0 if student.discount)
      amount[0] << student.outstanding_fee

      table amount ,:cell_style => { :size => 10 ,:align => :center}, :column_widths => { 0 => 65, 1 =>40,2 =>40,3 =>40,4 =>40,5 =>40,6 =>40,7 =>40,8 =>40,9 =>40,10 =>40,11 =>40,12 =>40, 13 => 50, 14 => 60, 15 => 65}
    end 
    
    table([["Total", " ", "£#{ @total_amount}","£#{[@students].flatten.map{|student| (student.type.fee.to_f/APP_CONFIG["discount"]) rescue 0 if student.discount}.compact.sum}", " £#{[@students].flatten.collect(&:outstanding_fee).compact.sum}"]], :cell_style => { :size => 10 ,:align => :center} , :column_widths => { 0 => 65, 1 =>480, 2 => 50, 3 => 60, 4 => 65 })
  end

  
end