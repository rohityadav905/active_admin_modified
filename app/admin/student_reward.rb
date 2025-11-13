ActiveAdmin.register_page "Student Reward" do

menu :parent => "Rewards", priority: 5,if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") ||  current_user.role.eql?("Teacher") }
  content title: "Reward Leader Board", only: :index do
    render 'admin/rewards/student_reward'
 end

 
 controller do
    
    def index  
      if params[:level_id].present? 
        @level = Level.find_by_id(params[:level_id])
        @students = @level.students
      else
        @students = Student.all
      end
      rewards = {}
      @students.each do |std|
        if params[:vote].eql?("Negative")
          rewards[std] = std.rewards.down_vote.count if !std.rewards.down_vote.count.zero?
        else
          rewards[std] = std.rewards.up_vote.count if !std.rewards.up_vote.count.zero?
        end
      end

      @rewards = rewards.sort_by{|k, v| -v}
        # if @rewards.present?
        #   session[:top_student] = @rewards.first.first.full_name
        # end
      # @students = @students.sort_by{|st| Student.find_by_id(st.first.id).rewards.count}.reverse
    end

    private

    def check_auth
      @authorize = current_user.admin? || current_user.role.eql?("Supervisor") || current_user.role.eql?("Teacher")
    end

    def authorize_access!
      if !check_auth
        authorize! :index, @authorize
      end      
    end
  end

end