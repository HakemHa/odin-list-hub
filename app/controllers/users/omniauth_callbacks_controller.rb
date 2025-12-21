class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  def google_oauth2
    auth = request.env["omniauth.auth"]
    @user = User.from_omniauth(auth)

    if @user.persisted?
      sign_in_and_redirect @user, event: :authentication
      set_flash_message(:notice, :success, kind: "Google") if is_navigational_format?
    else
      if auth.nil?
        redirect_to root_path
        return
      end
      session["devise.google_data"] = auth.except(:extra)
      redirect_to new_user_registration_url, alert: "Error signing in with Google"
    end
  end
end
