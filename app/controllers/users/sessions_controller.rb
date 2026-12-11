class Users::SessionsController < Devise::SessionsController
  respond_to :html, :json
  skip_before_action :verify_signed_out_user

  def new
    @hide_navbar = true
    super
  end

  # POST /users/sign_in
  def create
    self.resource = warden.authenticate!(auth_options)
    sign_in(resource_name, resource)
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  # DELETE /users/sign_out
  def destroy
    signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))
    respond_to do |format|
      format.html { redirect_to after_sign_out_path_for(resource_name), notice: "Signed out successfully." }
      format.json { render json: { message: "Logged out successfully" }, status: :ok }
    end
  end

  private

  def after_sign_in_path_for(resource)
    if resource.profile_completed
      root_path
    else
      edit_profile_path(resource)
    end
  end

  def respond_with(resource, _opts = {})
    respond_to do |format|
      format.html { redirect_to after_sign_in_path_for(resource), notice: "Signed in successfully" }
      format.json { render json: { user: resource.as_json(only: [ :id, :email, :role, :profile_completed ]) }, status: :ok }
    end
  end

  def respond_to_on_destroy
    respond_to do |format|
      format.html { redirect_to new_user_session_path }
      format.json { render json: { message: "Logged out successfully" }, status: :ok }
    end
  end
end
