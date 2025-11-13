module ActiveAdmin
  module CalendersHelper
    def holiday_list
      from = APP_CONFIG["yearstartday"].new_start_year.to_date
      to = APP_CONFIG["yearendday"].new_end_year.to_date
    	holiday = Holidays.between(from, to, :gb).map{|list| {
			 "dateFirst" => list[:date].to_date.strftime("%d/%m/%Y"),
			 "dateLast" =>  list[:date].to_date.strftime("%d/%m/%Y"),
			 "title" => list[:name].to_s,
			 "color" =>  "#800000",
       "content" => "Public Holiday"
			}}
      return holiday 
    end

    def key_event_list
      key_event = KeyEvent.all
    end
  end
end