class SalaryteacherreportPdf < Prawn::Document
	 

def initialize(teacher, payments_month, view)
    super(top_margin: 50)
    @teacher = teacher
    @payments_month = payments_month
    @view = view
    # text_box "Invoice # #{ @payment.id }", :align => :right
    text "#{APP_CONFIG['name']}", size: 30, style: :bold
    text "#{APP_CONFIG['address']}, #{APP_CONFIG['postcode']} | #{APP_CONFIG['tel']} | #{APP_CONFIG['fromemail']}", size: 10, style: :bold
    move_down 20
    text "Printed on: #{Time.now.to_formatted_s(:long)}", size: 10
    move_down 15
    text "Salary Report", size: 20, style: :bold
    move_down 10
    move_down 15
    text "#{@teacher.name}", size: 10, style: :bold
    move_down 10
    payments_row

  end


def payments_row
 # header = [["Amount", "Payment for", "Date"]] 
    @payments_month.sort.each do |month, tasks|
        move_down 10
        text "#{month.strftime('%B %Y')}", size: 20, style: :bold
        move_down 10
         table [["Amount", "Payment Type", "Date"]], :cell_style => { :size => 10 }, :column_widths => { 0 => 200, 1 => 200, 2 => 100} do
            row(0).font_style = :bold
            self.header = true
         end
          for task in tasks  
       table [[task.amount, task.payment_type, task.paid_on.to_date]], :cell_style => { :size => 10 }, :column_widths => { 0 => 200, 1 => 200, 2 => 100} do
        self.row_colors = ["DDDDDD", "FFFFFF"]
       end
  end 
end
end



end