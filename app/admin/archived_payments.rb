ActiveAdmin.register_page "Archived Payments" do
	menu :parent => "Archived"
	content do
		columns do
			column do
				panel "Deleted Payments" do
					paginated_collection(Payment.includes(:student).only_deleted.page(params[:page]).per(30), download_links: false) do
						table_for(collection, sortable: false) do
							column ("Name") { |payment| "#{payment.student.try(:first_name)}" }
							column :amount
							column :payment_for
							column :payment_type
							column "Paid on", :created_at
							column :deleted_at
							column ("Restore") do |payment|
							link_to "Restore", restore_admin_payment_path(payment), data: { confirm: "Are you sure you want to restore?"}
							end
						end
					end
				end
			end
		end
	end
end