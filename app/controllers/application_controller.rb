class ApplicationController < ActionController::Base
  # Every page is personal (your fridge, your recipes), so sign-in is required.
  # Devise's own sign-in and sign-up pages are skipped automatically.
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
  end
end
