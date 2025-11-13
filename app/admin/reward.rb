ActiveAdmin.register Reward do
	menu :parent => "Rewards"
	permit_params :compliment, :vote, :student_id, :teacher_id, :level_id
	actions :all, :except => [:new]

  index do
    selectable_column 
    column :id
    column ("Student Name") {|reward| "#{reward.student.first_name} #{reward.student.last_name}"}
    column :compliment
    column ("Thumbs up/down") do |v|
    	if v.vote.present?
    		"Thumbs Up"
    	else
    		"Thumbs Down"
    	end
    end
    column ("Classroom") do |c|
    	l = c.level_id
    	ln = Level.find(l)
    	ln.name
    end
    # column ("Give By") do |t|
    # 	ti = t.teacher_id
    # 	tn = User.find(ti)
    # 	tn.username
    # end
    actions dropdown: true do |reward|
    end
  end


	form do |f|
    f.inputs 'Details' do
      f.input :compliment
      f.input :vote , as: :check_boxes, :collection => ["Like", "Unlike"]
      f.input :student_id, input_html: { readonly: true }
      f.input :level_id, as: :radio, :collection => Reward.find(params[:id]).student.levels, include_blank: false
      f.actions
    end
  end

  controller do

		def create 
			if params[:rewards][:level_id].present?
				@student = Student.find_by_id(params[:student_id])
				@reward = @student.rewards.create(compliment: params[:rewards]["compliment"], vote: params[:rewards]["vote"], student_id: params[:student_id], teacher_id: current_user.id, level_id: params[:rewards][:level_id])
			# @reward = @student.rewards.new(reward_params)
				@reward.save
				flash[:notice] = 'Reward Successfully given'
				redirect_to :back
			end
		end 

		def update
			if params[:reward][:level_id].present?
				@student = Student.find_by_id(params[:reward]["student_id"])
				@reward = @student.rewards.find_by_id(params[:id])
				@reward.update_attributes(compliment: params[:reward]["compliment"], vote:(params[:reward]["vote"][1] == "Like") ? true : false, student_id: params[:reward]["student_id"], teacher_id: current_user.id, level_id: params[:reward][:level_id])
				redirect_to admin_reward_path
			end
		end
  end 
end