class Users::RegistrationsController < Devise::RegistrationsController
  respond_to :html, :json

  def new
    @hide_navbar = true
    super
  end

  # POST /users
  def create
    build_resource(sign_up_params)

    respond_to do |format|
      if resource.save
        sign_up(resource_name, resource)

        format.html { redirect_to after_sign_up_path_for(resource), notice: "Signed up successfully" }
        format.json { render :show, status: :created }
      else
        @hide_navbar = true
        clean_up_passwords resource
        set_minimum_password_length

        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: resource.errors, status: :unprocessable_entity }
      end
    end
  end

  private

  # Strong params for Devise sign-up
  # Role is permitted to allow users to choose between recruiter/applicant during registration
  # The value is validated against User.roles keys in the model
  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end

  def after_sign_up_path_for(resource)
    edit_profile_path(resource)
  end
end
