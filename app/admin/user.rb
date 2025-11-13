ActiveAdmin.register User do
 menu :parent => "others",if: proc{ current_user.admin? }
 # menu :parent => "Others"

  batch_action :destroy, confirm: "Are you sure you want to delete these users?" do |ids|
    deleted_users = 0
    undeleted_users = []
    ids.each do |id|
      @user = User.find(id)
      if current_user == @user
        undeleted_users<<@user.username
      else
        @user.destroy
        deleted_users = deleted_users + 1
      end     
    end
     respond_to do |format|
      if undeleted_users.present?
        if deleted_users > 0
          flash[:error] = "You can not delete yourself but have deleted #{deleted_users} users"
        else
          flash[:error] = "You can not delete yourself"
        end  
        format.html { redirect_to admin_users_path() }
      else
        format.html { redirect_to admin_users_path(), notice: "Successfully Deleted #{deleted_users} users" }
      end
     end 
  end

  permit_params :email, :password, :password_confirmation, :admin, :username, :role, :type_id, level_ids: []

  filter :email
  filter :username
  # filter :current_sign_in_at
  # filter :sign_in_count
  # filter :created_at
  index do
    selectable_column
    # id_column
    column :username
    column :email
    column :current_sign_in_at
    column :admin
    column :role
    actions dropdown: true
  end

  show :title => "Users" do
    attributes_table do
      row :username
      row :email
      row :current_sign_in_at
      row :last_sign_in_at
      row :sign_in_count
      row :current_sign_in_ip
      row :last_sign_in_ip
      row :admin
      row :created_at
    end
  end

  form do |f|
    f.inputs "Admin Details" do
      if current_user.admin?
        f.input :username
      else
        f.input :username, :input_html => {:disabled => true}
      end
      f.input :email
      f.input :password
      f.input :password_confirmation
      f.input :admin if can? :manage, User      
      f.input :role, :as => :select, :collection => ["Supervisor", "Teacher"] if can? :manage, User
      f.input :type_id, :as => :select, :collection => Type.all.map{ |type| ["#{type.name}", type.id] }
      f.input :levels, label: "Classrooms", :as => :check_boxes
    end
    f.actions
  end

  controller do 
    def create
      if params[:user][:admin] == "1"
        params[:user].update(:role => "")
      end  
      super
    end
    def update
      if params[:user][:admin] == "1"
        params[:user].update(:role => "")
      end  
      if params[:user][:password].blank? && params[:user][:password_confirmation].blank?
        params[:user].delete(:password)
        params[:user].delete(:password_confirmation)
      end
      super
    end
    def destroy
      @user = User.find(params[:id])
      respond_to do |format|
        if current_user == @user
          flash[:error] = "You can not delete yourself"
          format.html { redirect_to admin_users_path(id:@user) }
        else  
          @user.destroy
          format.html { redirect_to admin_users_path(), notice: "User was successfully destroyed" }
        end
      end  
    end  
  end
end