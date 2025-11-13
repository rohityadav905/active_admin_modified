class TeacherMailer < ApplicationMailer
	# default from: "#{APP_CONFIG['name']} <noreply@e-maktab.co.uk>"

	def general_email(teacher, message, subject, recipient)
    @message = message
    @teacher = teacher
    # @email = email
    @subject = subject
    @recipient = recipient
    mail(to: recipient, :reply_to => APP_CONFIG['fromemail'], name: @teacher.name, subject: @subject)
	end
end
