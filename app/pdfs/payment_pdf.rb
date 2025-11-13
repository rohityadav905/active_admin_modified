class PaymentPdf < Prawn::Document
	 

def initialize(payment, view)
    super(top_margin: 50)
    @payment = payment
    @view = view
    # text_box "Invoice # #{ @payment.id }", :align => :right
    text "#{APP_CONFIG['name']}", size: 30, style: :bold
    text "#{APP_CONFIG['address']}, #{APP_CONFIG['postcode']} | #{APP_CONFIG['tel']} | #{APP_CONFIG['fromemail']}", size: 10, style: :bold
    move_down 20
    text "Printed on: #{Time.now.to_formatted_s(:long)}", size: 10
    move_down 20
    payment_info
    move_down 30
    if @payment.payment_for == 'fees'
    text "The above payment for fees is valid from the dates shown below.", size: 10, style: :bold
    move_down 5
    end
    payment_info2
    move_down 30
    sig
  end

def sig
  text ".................................................................................................."
  move_down 20
  text "NAME:.........................................................."
  move_down 15
  text "SIGN:.........................................................."
  move_down 15
  text "DATE:.........................................................."
end


def price(num)
	@view.number_to_currency(num, unit: '£')
end

def payment_info
data = [["<b><font size='18'>Payment Receipt ##{@payment.id}</font></b>"],
["<b>First Name:</b>", "#{@payment.student.first_name}", "<b>Last name:</b>", "#{@payment.student.last_name}"],
["<b>Amount:</b>", "#{price(@payment.amount)}", "<b>Payment For:</b>", "#{@payment.payment_for.upcase}"],
["<b>Payment Type:</b>", "#{@payment.payment_type}", "<b>Paid on:</b>", "#{@payment.paid_on.strftime("%d-%m-%Y")}"],
["<b>Receipt No:</b>", "#{@payment.receipt}", "<b>Cheque No:</b>", "#{@payment.cheque}"]]
table(data, :row_colors => ["AED6F1", "D6EAF8"], :width => 550, :cell_style => {  border_color: "85C1E9", :inline_format => true })
end

def payment_info2
  if @payment.payment_for == 'fees'
data = 
[["<b>Valid from:</b>", "#{@payment.payment_from.strftime("%d-%m-%Y")}", "<b>Valid Until:</b>", "#{@payment.payment_until.strftime("%d-%m-%Y")}"]]
table(data, :row_colors => ["AED6F1", "D6EAF8"], :width => 550, :cell_style => {  border_color: "85C1E9", :inline_format => true })
  end 
end

end