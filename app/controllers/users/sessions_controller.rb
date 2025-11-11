class Users::SessionsController < Devise::SessionsController
  before_action :configure_sign_in_params, only: [:create]

  # POST /users/sign_in
  def create
    # Custom authentication logic to handle email OR mobile
    self.resource = User.find_for_database_authentication(login: sign_in_params[:login])

    if resource&.valid_password?(sign_in_params[:password])
      set_flash_message!(:notice, :signed_in)
      sign_in(resource_name, resource)
      yield resource if block_given?
      respond_with resource, location: after_sign_in_path_for(resource)
    else
      flash.now[:alert] = "Invalid login credentials"
      self.resource = resource_class.new(sign_in_params)
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /users/sign_out
  def destroy
    super
  end

  protected

  # Allow login field instead of email
  def configure_sign_in_params
    devise_parameter_sanitizer.permit(:sign_in, keys: [:login])
  end

  def after_sign_in_path_for(resource)
    authenticated_root_path 
  end
end
