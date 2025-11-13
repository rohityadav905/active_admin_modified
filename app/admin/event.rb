ActiveAdmin.register Event do
	menu :parent => "Others"
	permit_params :key_evnt_id, :description,:start_date,:end_date, :weekly_event,:monthly_event
	
  index do
    selectable_column
    id_column
    column :description
    column :start_date
    column :end_date
    actions dropdown: true
  end

	form do |f|
    f.inputs 'Event Details' do
      # f.input :name
      f.input :key_event_id, :as => :select, :collection => KeyEvent.all.map{ |key_event| ["#{key_event.name}", key_event.id] }
      f.input :description
      f.input :start_date,as: :datepicker,datepicker_options: { min_date: APP_CONFIG["yearstartday"].start_year.to_date.strftime("%Y-%m-%d"),max_date: APP_CONFIG["yearendday"].end_year.to_date.strftime("%Y-%m-%d")}
      f.input :end_date,as: :datepicker,datepicker_options: { min_date: APP_CONFIG["yearstartday"].start_year.to_date.strftime("%Y-%m-%d"),max_date: APP_CONFIG["yearendday"].end_year.to_date.strftime("%Y-%m-%d")}
      # f.input :weekly_event
      # f.input :monthly_event
      f.actions
    end
  end

 	controller do 
	 	def create
	 		event_start_date = params[:event]["start_date"]
      event_end_date = params[:event]["end_date"]
      Event.create(key_event_id: params[:event]["key_event_id"], description: params[:event]["description"],start_date: params[:event]["start_date"], end_date: params[:event]["end_date"]) if (params[:event]["start_date"].to_date >= Date.today && params[:event]["end_date"].to_date >= params[:event]["start_date"].to_date)
	 		# if params[:event]["weekly_event"] == "1"
	 		# 	(0..4).each do |week|
	 		# 		event_start_date= event_start_date.to_date if week.zero?
	 		# 		event_start_date= event_start_date.to_date+1.week unless week.zero?
    	#     event_end_date= event_end_date.to_date if week.zero?
    	#     event_end_date= event_end_date.to_date+1.week unless week.zero?
  		# 		Event.create(key_event_id: params[:event]["key_event_id"], description: params[:event]["description"],start_date: event_start_date, end_date: event_end_date, weekly_event: params[:event]["weekly_event"] ) if (event_start_date >= Date.today && event_end_date <= params[:event]["end_date"].to_date.end_of_month)
	 		# 	end
	 			
	 		# elsif params[:event]["monthly_event"] == "1"
				# event_start_date = params[:event]["start_date"]
				# event_end_date = params[:event]["end_date"]
    	#  	event_end_date = params[:event]["end_date"]
	 		# 	(0..11).each_with_index do |month, index|
	 		# 		event_start_date = event_start_date.to_date if index.zero?
	 		# 		event_end_date = event_end_date.to_date if index.zero?
  		# 		event_start_date = event_start_date.to_date + 1.month unless index.zero?
  		# 		event_end_date = event_end_date.to_date + 1.month unless index.zero?
  		# 		Event.create(key_event_id: params[:event]["key_event_id"], description: params[:event]["description"],start_date: event_start_date, end_date: event_end_date, monthly_event: params[:event]["monthly_event"] ) if (event_start_date >= Date.today)
	 		# 	end
	 		# else	
	 		# end
				redirect_to :admin_events
	 	end
	end

end