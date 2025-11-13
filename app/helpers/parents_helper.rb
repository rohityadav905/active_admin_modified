module ParentsHelper
	def get_attendance(student, day, m , y)		
		if @level
			student.attendances.where("DAY(attendance_date) = ? && MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && level_id = ?", day, m, y, @level.id).first
		else
			student.attendances.where("DAY(attendance_date) = ? && MONTH(attendance_date) = ? && YEAR(attendance_date) = ?", day, m, y)	
		end
	end

	def get_total_percentage_current(student, m, y)
		if @level
			total_attendace_p = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ? && level_id = ?",m, y, Time.zone.now.day, "Present", @level.id).count
    	total_attendace_l = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ? && level_id = ?",m, y, Time.zone.now.day, "Late", @level.id).count.to_f/2
		else
			total_attendace_p = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ?",m, y, Time.zone.now.day, "Present").count
    	total_attendace_l = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ?",m, y, Time.zone.now.day, "Late").count.to_f/2
    end

    total_attendace = (total_attendace_p + total_attendace_l).to_f
    total_attendace.eql?(0.0) ? 0 : ((total_attendace * 100) / Time.zone.now.day).round(1)
	end

	def get_total_percentage_given(student, m, y)
		if @level
			total_attendace_p = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ? && level_id = ?",m, y, "Present", @level.id).count
	    total_attendace_l = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ? && level_id = ?",m, y,"Late", @level.id).count.to_f/2
	  else
	  	total_attendace_p = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ?",m, y, "Present").count
	    total_attendace_l = student.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ?",m, y,"Late").count.to_f/2
	  end 

    total_attendace = (total_attendace_p + total_attendace_l).to_f
    total_attendace.eql?(0.0) ? 0 : ((total_attendace * 100) / Time.days_in_month(m, y)).round(1)
	end

	def get_level(level_id)
		Level.find_by(id: level_id)
	end

	def get_classroom_attendance(level, day, m , y)
		if @student
			level.attendances.where("DAY(attendance_date) = ? && MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && student_id = ?", day, m, y, @student.id).first
		else
			level.attendances.where("DAY(attendance_date) = ? && MONTH(attendance_date) = ? && YEAR(attendance_date) = ?", day, m, y)	
		end
	end

	def get_classroom_total_percentage_current(level, m, y)
		if @student
			total_attendace_p = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ? && student_id = ?",m, y, Time.zone.now.day, "Present", @student.id).count
    	total_attendace_l = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ? && student_id = ?",m, y, Time.zone.now.day, "Late", @student.id).count.to_f/2
		else
			total_attendace_p = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ?",m, y, Time.zone.now.day, "Present").count
    	total_attendace_l = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && DAY(attendance_date) <= ? && present = ?",m, y, Time.zone.now.day, "Late").count.to_f/2
    end

    total_attendace = (total_attendace_p + total_attendace_l).to_f
    total_attendace.eql?(0.0) ? 0 : ((total_attendace * 100) / Time.zone.now.day).round(1)
	end

	def get_classroom_total_percentage_given(level, m, y)
		if @student
			total_attendace_p = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ? && student_id = ?",m, y, "Present", @student.id).count
	    total_attendace_l = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ? && student_id = ?",m, y,"Late", @student.id).count.to_f/2
	  else
	  	total_attendace_p = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ?",m, y, "Present").count
	    total_attendace_l = level.attendances.where("MONTH(attendance_date) = ? && YEAR(attendance_date) = ? && present = ?",m, y,"Late").count.to_f/2
	  end 

    total_attendace = (total_attendace_p + total_attendace_l).to_f
    total_attendace.eql?(0.0) ? 0 : ((total_attendace * 100) / Time.days_in_month(m, y)).round(1)
	end

# -------------------------Monthly attendance and punctuality percentage calculation ---------------------------------------
	def initialized_local_variables
	  @present_day = 0
	  @late_day = 0
	  @absent_day = 0
	  @on_day = 0
	  @holiday_condition = false
	  @holiday_count = 0
	  @event_holidays = []
	  @overall_percentage = []
	  @public_holiday_counts = []
	  @event_holiday_counts = []
  end

  def reinialized_local_variables
	  @present_day = 0
	  @late_day = 0
	  @absent_day = 0
	  @on_day = 0
	  @holiday_count = 0
  end	

  def check_public_holiday(level,today,year,month,day,holiday_condition,holiday_count)
		@holiday_condition = holiday_condition
		@holiday_count = holiday_count    
    if (level.days).include?(Date::DAYNAMES[today.wday])
      date = Date.civil(year,month,day)
      if Holidays.on(date, :gb).present?
        @holiday_condition = true
        @holiday_count = @holiday_count + 1
      end
    end
    return @holiday_condition,@holiday_count  
  end	

  def check_event_holiday(level,today,holiday_condition,holiday_count)
		@holiday_condition = holiday_condition
		@holiday_count = holiday_count    
    if (level.days).include?(Date::DAYNAMES[today.wday])
      if @event_holidays.include?(today.to_date.to_s)
        @holiday_condition = true
        @holiday_count = @holiday_count + 1
      end
    else
      if @event_holidays.include?(today.to_date.to_s)
        @holiday_condition = true
      end
    end
    return @holiday_condition,@holiday_count  
  end	

	def get_monthly_weekday_attendance(present_day,holiday_count,on_day)
		total_day = on_day - holiday_count
    monthly_percentage = (present_day.to_f/total_day)*100
    monthly_percentage = number_with_precision(monthly_percentage, :precision => 2)
	end

	def get_monthly_weekend_attendance(present_day,holiday_count,on_day)
		total_day = on_day - holiday_count
    monthly_percentage = (present_day.to_f/total_day)*100
    monthly_percentage = number_with_precision(monthly_percentage, :precision => 2)
	end

	def get_monthly_weekday_punctuality_attendance(holiday_count,late_day,absent_day,on_day)
		total_day = on_day - holiday_count
    total_late_and_absent_day = late_day + absent_day
    monthly_punctuality_percentage = 100-(total_late_and_absent_day.to_f/total_day*100)
    monthly_punctuality_percentage = number_with_precision(monthly_punctuality_percentage, :precision => 2)
	end

	def get_monthly_weekend_punctuality_attendance(holiday_count,late_day,absent_day,on_day)
		total_day = on_day - holiday_count
    total_late_and_absent_day = late_day + absent_day
    monthly_punctuality_percentage = 100-(total_late_and_absent_day.to_f/total_day*100)
    monthly_punctuality_percentage = number_with_precision(monthly_punctuality_percentage, :precision => 2)
	end
# ------------------------------------------------------Find Event Holidays----------------------------------------------------------------------------------------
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
# --------------------------------------------------Yearly Attendance work -----------------------------------------------------------------------
# ----------------------------------------Yearly attendance and punctuality percentage -----------------------------------------------------------------
	def initialized_yearly_variables
	 @yearly_total_weekdays = []
	 @yearly_total_weekend = []
	 @weekend = []
   @weekdays = []
	 @present_day = 0
	 @days = 0
	 @yearly_total_present_day = 0
	 @yearly_total_weekend = []
	 @yearly_total_days = 0
	 @yearly_total_holidays = 0
	 @yearly_late_day = 0
	 @yearly_absent_day = 0
   @holiday_condition = false
  end

  def reinitialized_yearly_variables
    @weekdays = []
    @weekend = []
    @present_day = 0
    @days = 0
    @late_day = 0
    @absent_day = 0
    @holiday_condition = false
    @holiday_count = 0  
  end	

	def get_monthly_in_weekday_percentage(days,weekend,present_day,holiday_count)
    on_days = days - weekend.size
    total_on_days = on_days - holiday_count
    monthly_percentage = (present_day.to_f/total_on_days)*100
    monthly_percentage = number_with_precision(monthly_percentage, :precision => 2)
	end

	def get_monthly_in_weekday_punctuality_percentage(holiday_count,late_day,absent_day,days,weekend)
    on_days = days - weekend.size
    total_on_days = on_days - holiday_count
    total_late_and_absent_day = late_day + absent_day
    monthly_punctuality_percentage = 100-(total_late_and_absent_day.to_f/total_on_days*100)
    monthly_punctuality_percentage = number_with_precision(monthly_punctuality_percentage, :precision => 2)
	end

	def get_yearly_weekdaysclassroom_percentage(yearly_total_days,yearly_total_weekend,yearly_total_present_day,yearly_total_holidays)
    on_days = yearly_total_days - yearly_total_weekend.size
    total_on_days = on_days - yearly_total_holidays
    yearly_percentage = (yearly_total_present_day.to_f/total_on_days)*100
    yearly_percentage = number_with_precision((yearly_percentage).abs, :precision => 2)
	end	

	def get_yearly_weekdaysclassroom_punctuality_percentage(yearly_total_days,yearly_total_weekend,yearly_total_holidays,yearly_late_day,yearly_absent_day)
    on_days = yearly_total_days - yearly_total_weekend.size
    total_on_days = on_days - yearly_total_holidays
    total_late_and_absent_day = yearly_late_day + yearly_absent_day
    yearly_punctuality_percentage = 100-(total_late_and_absent_day.to_f/total_on_days*100)
    yearly_punctuality_percentage = number_with_precision(yearly_punctuality_percentage, :precision => 2)
	end
# --------------------------------------------Weekend Classroom Calculation-------------------------------------------------------
	def get_yearly_weekendclassroom_percentage(yearly_total_days,yearly_total_weekdays,yearly_total_present_day)
	  total_yearly_weekend_days = yearly_total_days - yearly_total_weekdays.size 
	  yearly_percentage = (yearly_total_present_day.to_f/total_yearly_weekend_days)*100 
	  yearly_percentage = number_with_precision((yearly_percentage).abs, :precision => 2) 
	end	

	def get_monthly_in_weekend_attendance(days,weekdays,present_day)
    total_weekend_days = days - weekdays.size
    monthly_percentage = (present_day.to_f/total_weekend_days)*100
    monthly_percentage = number_with_precision(monthly_percentage, :precision => 2)
	end
# --------------------------------------------Calculate hash for yearly work -----------------------------------------------------------------------
	def calculate_day_difference(start_month_day,days_difference)
    if days_difference == 1 && start_month_day == 6
    hash = {0=>(1..(6+days_difference)), 1=>(1..(5+days_difference)), 2=>(1..(4+days_difference)), 3=>(1..(3)+days_difference), 4=>(1..(2+days_difference)), 5=>(1..(1+days_difference)), 6=>[1..days_difference]}
    else
    hash = {0=>(1..(6+days_difference)), 1=>(1..(5+days_difference)), 2=>(1..(4+days_difference)), 3=>(1..(3)+days_difference), 4=>(1..(2+days_difference)), 5=>(1..(1+days_difference)), 6=>[]}
    end
	end	
end

# ---------------------------------------------Some other view's methods------------------------------------------------------

	def variable_increment (late_day,yearly_late_day,present_day,yearly_total_present_day)
		@late_day = late_day
		@yearly_late_day = yearly_late_day
		@present_day = present_day
		@yearly_total_present_day = yearly_total_present_day
    late_day = late_day + 1
    yearly_late_day = yearly_late_day + 1
    present_day = present_day +1
    yearly_total_present_day = yearly_total_present_day + 1
		@late_day = late_day
		@yearly_late_day = yearly_late_day
		@present_day = present_day
		@yearly_total_present_day = yearly_total_present_day
	end 

	def find_months(y)
    string_year = find_string_start_date(y)
    start_date = Date.parse(string_year).strftime("%d-%m-%Y").to_date
    string_year = find_string_end_date(y)
    end_date = Date.parse(string_year).strftime("%d-%m-%Y").to_date + 1. year
    months = (start_date..end_date).map{ |m| m.strftime('%Y%m') }.uniq.map{ |m| Date::ABBR_MONTHNAMES[ Date.strptime(m, '%Y%m').mon ] }
    return months,start_date,end_date
	end  

	def find_start_day (month,start_date,end_date,after_dec,m)
    if month == "Dec"
      after_dec = 1
    end
    if after_dec == 1
      if month == "Dec"
        start_day = Date.new(start_date.year, m, 1).wday
      else
        start_day = Date.new(end_date.year, m, 1).wday
      end
    else
      start_day = Date.new(start_date.year, m, 1).wday
    end
    return start_day
	end	

	def find_start_month_day (after_dec,month,m,start_date,end_date)
    if after_dec == 1
      if month == "Dec"
        start_month_day = Date.new(start_date.year, m, 1).wday
      else
        start_month_day = Date.new(end_date.year, m, 1).wday
      end
    else
      start_month_day = Date.new(start_date.year, m, 1).wday
    end
    return start_month_day 
  end
  
  def find_days_difference (after_dec,month,m,start_date,end_date)
    if after_dec == 1
      if month == "Dec"
        days_difference = 31-(Time.days_in_month(m, start_date.year))
      else
        days_difference = 31-(Time.days_in_month(m, end_date.year))
      end
    else
      days_difference = 31-(Time.days_in_month(m, start_date.year))
    end
    return days_difference 
	end

  def find_public_holidays(start_date,m,day,level,today)
    @public_holiday_counts = check_public_holiday(level,today,start_date.year,m,day,@holiday_condition,@holiday_count)
    @holiday_condition = @public_holiday_counts[0]
    @holiday_count = @public_holiday_counts[1]
  end  

  def find_event_holidays(level,today)
    @event_holiday_counts = check_event_holiday(level,today,@holiday_condition,@holiday_count)
    @holiday_condition = @event_holiday_counts[0]
    @holiday_count = @event_holiday_counts[1]
  end  

  def get_month_year(after_dec, month,start_date,end_date)
    if month != "Dec" && after_dec == 1
      return end_date.year
    elsif month == "Dec" &&  after_dec == 1
      return start_date.year
    elsif after_dec != 1
      return start_date.year
    end
  end  

  def get_start_end_date(y)
    start_date = Date.parse(find_string_start_date(y)).strftime("%d-%m-%Y").to_date
    end_date = Date.parse(find_string_end_date(y)).strftime("%d-%m-%Y").to_date + 1. year
    months = (start_date..end_date).map{ |m| m.strftime('%Y%m') }.uniq.map{ |m| Date::ABBR_MONTHNAMES[ Date.strptime(m, '%Y%m').mon ] }
    return months,start_date,end_date
  end  

  def get_current_day(month,after_dec,start_date,end_date,m,day)
    @days = @days + 1
    @yearly_total_days = @yearly_total_days + 1
    if after_dec == 1
      if month == "Dec"
        return DateTime.new(start_date.year,m,day)
      else
        return DateTime.new(end_date.year,m,day)
      end
    else
      return DateTime.new(start_date.year,m,day)
    end
  end  