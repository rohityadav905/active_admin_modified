class CalendarsController < ApplicationController

	def event_calender
    render json: Event.calender_all
  end

  def level_pdf
    @level = Level.find_by_id(params[:level])
    respond_to do |format|
      format.pdf do
      event = WickedPdf.new.pdf_from_string(render_to_string("calendars/level.pdf.erb",:layout => false),
         :orientation => 'Landscape',
         :enable_plugins => true,
       )
        send_data event,
          filename: "level.pdf",
          type: 'application/pdf'
      end   
    end
  end 
  
  def letter_pdf
    @level = Level.find_by_id(params[:level])
    @letter = Letter.find_by_id(params[:letter])
    respond_to do |format|
      format.html
      format.pdf do
        event = WickedPdf.new.pdf_from_string(render_to_string("calendars/letter_pdf.pdf.erb"),
         :layout => false,
         :page_size => 'A4',
         :show_as_html => true, 
         :enable_plugins => true,
        )
        send_data event,
         filename: "#{@letter.name}.pdf",
         type: 'application/pdf',
         disposition: 'attachment'
      end   
    end
  end 
  
  def parent_letter_pdf  
    @parent = Parent.find_by_id(params[:parent])
    @letter = Letter.find_by_id(params[:letter])
    respond_to do |format|
      format.html
      format.pdf do
        event = WickedPdf.new.pdf_from_string(render_to_string("calendars/parent_letter_pdf.pdf.erb"),
         :layout => false,
         :page_size => 'A4',
         :show_as_html => true, 
         :enable_plugins => true,
        )
        send_data event,
         filename: "#{@letter.name}.pdf",
         type: 'application/pdf',
         disposition: 'attachment'
      end   
    end
  end   

  def student_letter_pdf
    @letter = Letter.find_by_id(params[:letter])
    respond_to do |format|
      format.html
      format.pdf do
      event = WickedPdf.new.pdf_from_string(render_to_string("calendars/student_letter_pdf.pdf.erb"),
       :layout => false,
       :page_size => 'A4',
       :show_as_html => true, 
       :enable_plugins => true,
      )
      send_data event,
       filename: "#{@letter.name}.pdf",
       type: 'application/pdf',
       disposition: 'attachment'
      end   
    end
  end  

  def event_calender_pdf
    @events = Event.all
    start_date = APP_CONFIG["yearstartday"].start_year.to_date
    end_date = APP_CONFIG["yearendday"].end_year.to_date.year
    @year_day = []
    (start_date.month..start_date.month+11).each do |month|
      month_day = []
      month, year = (month<=12) ? [month, start_date.year] : [(month-12),start_date.year+1]
      count = Time.days_in_month(month, year)
      (1..count).each do |day|
        month_day.push("#{day}-#{month}-#{year}")
      end
      @year_day << month_day
    end
   	respond_to do |format|
   		format.pdf do
      event = WickedPdf.new.pdf_from_string(render_to_string("calendars/event_calendar.pdf.erb",:layout => false),
      	 :orientation => 'Landscape',
      	 :enable_plugins => true,
       )
				send_data event,
	        filename: "event_calender.pdf",
	        type: 'application/pdf'
      end   
    end
  end

end
