class UserMailer < ApplicationMailer
  default from: "ListHub <#{ENV["GMAIL_USERNAME"]}>"

  def welcome_email(user)
    @user = user
    @url = "http://localhost:3000/users/sign_in"
    mail(to: @user.email, subject: "Welcome to ListHub")
  end
end
