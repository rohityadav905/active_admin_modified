ActiveAdmin.register Letter do
  menu priority: 7
	permit_params :name, :description, :content, :letter_per_page

  form do |f|
    f.inputs 'New Letter' do
      f.input :name, hint: "Enter the name of the Letter e.g. Hifz"
      f.input :description, hint: "Enter description"
      f.input :content, :as => :ckeditor, hint: "You can use the following tags in the letter for dynamic insert of names: ::parent.name::, ::parent.address::, ::parent.city::, ::parent.postcode::, ::parent.mobile::, ::parent.email::, ::student.name::, ::student.email::, ::student.address::, ::student.postcode::, ::student.status::, ::student.outstanding_fee::"
      f.input :letter_per_page, hint: "Max limit is 3"
    end
    f.actions
  end

	index :title => "Letter Templates" do
	  selectable_column if can? :manage, Letter
	  column ("Name"), sortable: "name" do |letter|
	    link_to(letter.name, admin_letter_path(letter))
	  end
	  column :description
	  # column ("Content") {|letter| Nokogiri::HTML(letter.content).text}
	  column :letter_per_page
	  actions dropdown: true do |letter|
	  end
	end

  show :title => proc { |letter| "#{letter.name}"} do
    tabs do
      tab 'Letter details' do
      	attributes_table do
          row ("Name") {|letter| letter.name}
          row :description
          row ("Content") {|letter| Nokogiri::HTML(letter.content).text}
          row :letter_per_page
          row :created_at
        end
      active_admin_comments
   		end
  	end
	end

  controller do

		def create
      if (1..3).include?(params[:letter][:letter_per_page].to_i)
      	super
      else
				respond_to do |format|
          flash[:error] = "Enter letter_per_page between 0 to 3"
          format.html { redirect_to new_admin_letter_path() }
        end
      end
    end

		def update
      if (1..3).include?(params[:letter][:letter_per_page].to_i)
      	super
      else
				respond_to do |format|
          flash[:error] = "Enter letter_per_page between 0 to 3"
          format.html { redirect_to :back }
        end
      end
    end

  end

end
