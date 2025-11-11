class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_permitted_parameters, only: [:create, :update]

  def create
    build_resource(sign_up_params)

    assign_login_field(resource, sign_up_params[:login])

    if resource.save
      yield resource if block_given?
      if resource.active_for_authentication?
        set_flash_message! :notice, :signed_up
        sign_up(resource_name, resource)
        redirect_to after_sign_up_path_for(resource), status: :see_other
      else
        set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
        expire_data_after_sign_in!
        redirect_to after_inactive_sign_up_path_for(resource), status: :see_other
      end
    else
      clean_up_passwords resource
      set_minimum_password_length
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      respond_with resource, status: :unprocessable_entity
    end
  end

  def update
    if resource.identities.exists? && resource.encrypted_password.blank?
      # OAuth user can set password without current_password
      update_params = account_update_params.except(:current_password)
      if resource.update(update_params)
        bypass_sign_in(resource)
        flash[:notice] = "Account updated successfully"
        redirect_to authenticated_root_path
      else
        render :edit, status: :unprocessable_entity
      end
    else
      super
    end
  end


  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :login, :email, :mobile_number])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :login, :email, :mobile_number])
  end

  def after_sign_up_path_for(resource)
    authenticated_root_path
  end

  private

  def assign_login_field(user, login)
    return if login.blank?

    if login.match?(/\A\d{10}\z/)
      user.mobile_number = login
    elsif URI::MailTo::EMAIL_REGEXP.match?(login)
      user.email = login
    else
      user.errors.add(:login, "must be a valid email address or 10-digit mobile number")
    end
  end
end
