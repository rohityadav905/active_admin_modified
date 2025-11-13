ActiveAdmin.register_page "Maktab" do
	menu :parent => "Others"
	# menu priority: 6
# APP_CONFIG = YAML.load_file("#{Rails.root}/config/config.yml")[Rails.env]
content do
	columns do
		column do
			panel "Maktab information/Settings" do
				h3 "Name: #{APP_CONFIG['name']}"
				h3 "Address: #{APP_CONFIG['address']}"
				h3 "Postcode: #{APP_CONFIG['postcode']}"
				h3 "Tel: #{APP_CONFIG['tel']}"
				h3 "Email: #{APP_CONFIG['fromemail']}"
				h3 "Payment type: #{APP_CONFIG['payment']}"
				h3 "Direct debit date: #{APP_CONFIG['membershipexp']}"
				h3 "Year start day: #{APP_CONFIG['yearstartday']}"
				h3 "Year end day: #{APP_CONFIG['yearendday']}"
			end
		end
	end
end

end

