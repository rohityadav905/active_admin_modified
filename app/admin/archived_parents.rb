ActiveAdmin.register_page "Archived Parents" do
	menu :parent => "Archived"
	content do
		columns do
			column do
				panel "Deleted Parents" do
					paginated_collection(Parent.only_deleted.page(params[:page]).per(30), download_links: false) do
						table_for(collection, sortable: false) do
							if Parent.only_deleted.count == 0
									h2 "No Parents"
								else
								column :name
								# column :email
								column :mobile
                column :postcode
								column :deleted_at
								column ("Restore") do |s|
									link_to "Restore", restore_admin_parent_path(s), data: { confirm: "Are you sure you want to restore?"}
								end
								column ("Delete") do |s|
									link_to "Delete", delete_admin_parent_path(s), data: { confirm: "Are you sure? Deleting this record will delete it for good!"}
								end
							end
						end
					end
				end
			end
		end
	end
end
