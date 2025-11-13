class ParentMailer < ApplicationMailer
	# default from: "#{APP_CONFIG['name']} <#{APP_CONFIG['fromemail']}>"

def test_email(parent)
	@parent = parent
	@url = 'http://localhost:3000/admin'
	mail(to: 'email@email.com', subject: 'Fee Reminder')
end

def general_email(parent, message, subject, recipient)
    @message = message
    @parent = parent
    # @email = email
    @subject = subject
    @recipient = recipient
    mail(to: recipient, :reply_to => APP_CONFIG['fromemail'], name: @parent.name, subject: @subject)
	end

def welcome_email(parent)
    @parent = parent
    @student = @parent.students
    mail(to: @parent.email, :reply_to => APP_CONFIG['fromemail'], subject: 'Welcome to maktab')
	end

def payment_reminder(student,pay)
    @student = student
    @payment = pay
    @parent = @student.parent
    mail(to: @parent.email, :reply_to => APP_CONFIG['fromemail'], subject: 'Payment reminder')
end

def send_receipt(payment)
    @payment = payment
    @student = @payment.student
    @parent = @student.parent
    mail(to: @parent.email, :reply_to => APP_CONFIG['fromemail'], subject: "Receipt for your payment ##{@payment.id}")
    end
end