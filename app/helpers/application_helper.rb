module ApplicationHelper

	def find_string_start_date (y)
    start_date = APP_CONFIG['yearstartday'].new_start_year.to_date
    start_y = y
    start_m = start_date.month
    start_d = start_date.day
    string_year = "#{start_y}-0#{start_m}-0#{start_d}"
    if start_m.to_s.size == 1 && start_d.to_s.size == 1
      string_year = "#{start_y}-0#{start_m}-0#{start_d}"
    elsif  start_m.to_s.size == 1 && start_d.to_s.size != 1
      string_year = "#{start_y}-0#{start_m}-#{start_d}"
    elsif start_m.to_s.size != 1 && start_d.to_s.size == 1    
      string_year = "#{start_y}-#{start_m}-0#{start_d}"
    else    
      string_year = "#{start_y}-#{start_m}-#{start_d}"
    end
	end	

	def find_string_end_date (y)
    end_date = APP_CONFIG['yearendday'].new_end_year.to_date
	  end_y = y
    end_m = end_date.month
    end_d = end_date.day
    if end_m.to_s.size == 1 && end_d.to_s.size == 1
      string_year = "#{end_y}-0#{end_m}-0#{end_d}"
    elsif  end_m.to_s.size == 1 && end_d.to_s.size != 1
      string_year = "#{end_y}-0#{end_m}-#{end_d}"
    elsif end_m.to_s.size != 1 && end_d.to_s.size == 1    
      string_year = "#{end_y}-#{end_m}-0#{end_d}"
    else    
      string_year = "#{end_y}-#{end_m}-#{end_d}"
    end
  end  

  def get_event_holidays
    event_holidays = []
    Event.all.each do |event|
      if KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holiday".downcase) : nil || KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holidays".downcase) : nil
        between = (event.start_date..event.end_date).map { |d| d.strftime("%Y-%m-%d") }      
        between.each do |between|
          event_holidays << between
        end
      end
    end
    return event_holidays
  end  

  def get_public_holidays
    public_holidays = []
    Event.all.each do |event|
      if KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holiday".downcase) : nil || KeyEvent.find(event.key_event_id).name.present? ? (KeyEvent.find(event.key_event_id).name).downcase.include?("holidays".downcase) : nil
        between = (event.start_date..event.end_date).map { |d| d.strftime("%Y-%m-%d") }      
        between.each do |between|
          public_holidays << between
        end
      end
    end
    return public_holidays
  end 

end
