class SalaryPdf < Prawn::Document
	 
  def initialize(wage, view)
      super(top_margin: 50)
      @wage = wage
      @view = view
      # text_box "Invoice # #{ @wage.id }", :align => :right
      text "#{APP_CONFIG['name']}", size: 30, style: :bold
      text "#{APP_CONFIG['address']}, #{APP_CONFIG['postcode']} | #{APP_CONFIG['tel']} | #{APP_CONFIG['fromemail']}", size: 10, style: :bold
      move_down 20
      text "Printed on: #{Time.now.to_formatted_s(:long)}", size: 10
      move_down 20
      wage_info
      move_down 30
      move_down 30
  end

  def price(num)
  	@view.number_to_currency(num, unit: '£')
  end

  def wage_info
  data = [["<b><font size='18'>Pay Slip ##{@wage.id}</font></b>"],
  ["<b>Employee No:</b>", "#{@wage.teacher.employee_number}", "<b>Employee Name:</b>", "#{@wage.teacher.name}"],
  ["<b>Job Title:</b>", "#{@wage.teacher.job_title}", "<b>Contract Type:</b>", "#{@wage.teacher.contract_type}"],
  ["<b>Salary Amount:</b>", "#{price(@wage.amount)}", "<b>Salary Month:</b>", "#{@wage.paid_on.strftime("%B %Y")}"]]
  table(data, :row_colors => ["AED6F1", "D6EAF8"], :width => 550, :cell_style => {  border_color: "85C1E9", :inline_format => true })
  end
end