require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  setup do
    @applicant = User.create!(email: "applicant@example.com", password: "password", password_confirmation: "password", role: "applicant")
    @recruiter = User.create!(email: "recruiter@example.com", password: "password", password_confirmation: "password", role: "recruiter")
  end

  test "should get index as guest" do
    get root_url
    assert_response :success
  end

  test "should redirect to edit profile if applicant profile not completed" do
    sign_in @applicant
    get root_url
    assert_redirected_to edit_profile_path(@applicant)
  end

  test "should redirect to edit profile if recruiter profile not completed" do
    sign_in @recruiter
    get root_url
    assert_redirected_to edit_profile_path(@recruiter)
  end

  test "should show dashboard for applicant with completed profile" do
    @applicant.profile.update!(first_name: "John", last_name: "Doe", location: "NYC", contact: "+1234567890")
    @applicant.profile.photo.attach(io: StringIO.new("fake"), filename: "photo.jpg", content_type: "image/jpeg")
    @applicant.profile.resume.attach(io: StringIO.new("fake"), filename: "resume.pdf", content_type: "application/pdf")
    @applicant.update!(profile_completed: true)

    sign_in @applicant
    get root_url
    assert_response :success
  end

  test "should show dashboard for recruiter with completed profile" do
    @recruiter.profile.update!(company_name: "Company Inc", location: "NYC", contact: "+1234567890")
    @recruiter.profile.photo.attach(io: StringIO.new("fake"), filename: "photo.jpg", content_type: "image/jpeg")
    @recruiter.update!(profile_completed: true)

    sign_in @recruiter
    get root_url
    assert_response :success
  end
end
