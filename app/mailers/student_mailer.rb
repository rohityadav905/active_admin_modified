class StudentMailer < ApplicationMailer
	# default from: "#{APP_CONFIG['name']} <#{APP_CONFIG['fromemail']}>"

	def general_email(student, message, subject, recipient)
	    @message = message
	    @student = student
	    # @email = email
	    @subject = subject
	    @recipient = recipient
	    mail(to: recipient, :reply_to => APP_CONFIG['fromemail'], name: @student.name, subject: @subject)
	end

	def send_receipt(payment)
	    @payment = payment
	    @student = @payment.student
	    # @parent = @student.parent
	    mail(to: @student.email, :reply_to => APP_CONFIG['fromemail'], subject: "Receipt for your payment ##{@payment.id}")
    end
end
