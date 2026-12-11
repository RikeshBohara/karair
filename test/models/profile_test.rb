require "test_helper"

class ProfileTest < ActiveSupport::TestCase
  setup do
    @applicant_user = User.create!(email: "applicant@example.com", password: "password", password_confirmation: "password", role: "applicant")
    @recruiter_user = User.create!(email: "recruiter@example.com", password: "password", password_confirmation: "password", role: "recruiter")
  end

  test "should require first_name and last_name for applicant" do
    profile = Profile.new(user: @applicant_user, location: "New York", contact: "+1234567890")
    assert_not profile.valid?
    assert_includes profile.errors[:first_name], "can't be blank"
    assert_includes profile.errors[:last_name], "can't be blank"
  end

  test "should require company_name for recruiter" do
    profile = Profile.new(user: @recruiter_user, location: "New York", contact: "+1234567890")
    assert_not profile.valid?
    assert_includes profile.errors[:company_name], "can't be blank"
  end

  test "should require location for all users" do
    profile = Profile.new(user: @applicant_user, first_name: "John", last_name: "Doe", contact: "+1234567890")
    assert_not profile.valid?
    assert_includes profile.errors[:location], "can't be blank"
  end

  test "should validate contact format" do
    profile = Profile.new(user: @applicant_user, first_name: "John", last_name: "Doe", location: "New York", contact: "invalid")
    assert_not profile.valid?
    assert_includes profile.errors[:contact], "must be a valid phone number"
  end

  test "should allow valid contact format" do
    profile = Profile.new(user: @applicant_user, first_name: "John", last_name: "Doe", location: "New York", contact: "+1234567890")
    assert profile.valid?
  end

  test "completed? returns false for incomplete applicant profile" do
    profile = @applicant_user.profile
    assert_not profile.completed?
  end

  test "completed? returns false for incomplete recruiter profile" do
    profile = @recruiter_user.profile
    assert_not profile.completed?
  end
end
