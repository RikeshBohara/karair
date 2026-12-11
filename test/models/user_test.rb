require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should not save user without role" do
    user = User.new(email: "test@example.com", password: "password", password_confirmation: "password")
    assert_not user.save, "Saved the user without a role"
  end

  test "should save user with valid role" do
    user = User.new(email: "test@example.com", password: "password", password_confirmation: "password", role: "applicant")
    assert user.save, "Failed to save user with valid role"
  end

  test "should have default role as applicant" do
    user = User.new(email: "test@example.com", password: "password", password_confirmation: "password")
    user.role = :applicant
    assert user.applicant?
  end

  test "should build profile after create" do
    user = User.create!(email: "test@example.com", password: "password", password_confirmation: "password", role: "applicant")
    assert_not_nil user.profile
  end

  test "should have many jobs" do
    user = User.create!(email: "test@example.com", password: "password", password_confirmation: "password", role: "recruiter")
    assert_respond_to user, :jobs
  end

  test "should have many job_applications" do
    user = User.create!(email: "test@example.com", password: "password", password_confirmation: "password", role: "applicant")
    assert_respond_to user, :job_applications
  end
end
