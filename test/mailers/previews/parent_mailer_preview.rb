# Preview all emails at http://localhost:3000/rails/mailers/parent_mailer
class ParentMailerPreview < ActionMailer::Preview

	def reminder_email
		ParentMailer.reminder_email(Parent.first)
	end

	def welcome_email
		 ParentMailer.welcome_email(Parent.first)
	end

end
