require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email: "test@example.com", password: "password", password_confirmation: "password", role: "applicant")
    sign_in @user
  end

  test "should get edit" do
    get edit_profile_path(@user)
    assert_response :success
  end

  test "should update profile" do
    patch profile_path(@user), params: { profile: { first_name: "John", last_name: "Doe", location: "NYC", contact: "+1234567890" } }
    assert_redirected_to root_path
    @user.reload
    assert_equal "John", @user.profile.first_name
    assert_equal "Doe", @user.profile.last_name
  end

  test "should not allow updating another user's profile" do
    other_user = User.create!(email: "other@example.com", password: "password", password_confirmation: "password", role: "applicant")
    patch profile_path(other_user), params: { profile: { first_name: "Hacked" } }
    assert_redirected_to profile_path(other_user)
  end

  test "should show profile" do
    get profile_path(@user)
    assert_response :success
  end

  test "should redirect to edit if profile not completed when showing" do
    @user.update!(profile_completed: false)
    get profile_path(@user)
    assert_redirected_to edit_profile_path(@user)
  end
end
