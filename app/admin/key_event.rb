ActiveAdmin.register KeyEvent do
	menu :parent => "Others", priority: 6,if: proc{ current_user.admin? || current_user.role.eql?("Supervisor") }
	permit_params :color, :name #:event_id

  index do
    selectable_column
    id_column
    column :name
    column :color
    actions dropdown: true
  end

	form do |f|
    f.inputs 'Key Event Details' do
      f.input :color,as: :color_picker, palette: ["#FF0000", "#800000", "#FFCC00", "#808000", "#00FF00", "#008000", "#00FFFF", "#008080", "#800080", "#CCEEFF", "#CD5C5C", "#FFA500", "#FF6EB4"]
      f.input :name
      # f.input :event_id, :as => :select, :collection => Event.all.map{ |event| ["#{event.name}", event.id] }
      f.actions
    end
  end
end