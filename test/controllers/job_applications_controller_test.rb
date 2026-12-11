require "test_helper"

class JobApplicationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @recruiter = User.create!(email: "recruiter@example.com", password: "password", password_confirmation: "password", role: "recruiter")
    @applicant = User.create!(email: "applicant@example.com", password: "password", password_confirmation: "password", role: "applicant")
    @recruiter.profile.update!(company_name: "Company Inc", location: "NYC", contact: "+1234567890")
    @recruiter.profile.photo.attach(io: StringIO.new("fake"), filename: "photo.jpg", content_type: "image/jpeg")
    @recruiter.update!(profile_completed: true)
    @applicant.profile.update!(first_name: "John", last_name: "Doe", location: "NYC", contact: "+1234567890")
    @applicant.profile.photo.attach(io: StringIO.new("fake"), filename: "photo.jpg", content_type: "image/jpeg")
    @applicant.profile.resume.attach(io: StringIO.new("fake"), filename: "resume.pdf", content_type: "application/pdf")
    @applicant.update!(profile_completed: true)

    @job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
  end

  test "should get index for job owner" do
    sign_in @recruiter
    get job_job_applications_url(@job)
    assert_response :success
  end

  test "should not get index for non-owner" do
    sign_in @applicant
    get job_job_applications_url(@job)
    assert_redirected_to jobs_path
  end

  test "should get new" do
    sign_in @applicant
    get new_job_job_application_url(@job)
    assert_response :success
  end

  test "should create job application" do
    sign_in @applicant
    assert_difference("JobApplication.count") do
      post job_job_applications_url(@job), params: { job_application: { cover_letter: "I am interested" } }
    end
    assert_redirected_to job_path(@job)
  end

  test "should not create duplicate application" do
    sign_in @applicant
    JobApplication.create!(user: @applicant, job: @job, cover_letter: "First application")
    assert_no_difference("JobApplication.count") do
      post job_job_applications_url(@job), params: { job_application: { cover_letter: "Second application" } }
    end
    assert_response :unprocessable_entity
  end

  test "should show job application" do
    job_application = JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
    sign_in @applicant
    get job_job_application_url(@job, job_application)
    assert_response :success
  end

  test "recruiter can view applications for their job" do
    job_application = JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
    sign_in @recruiter
    get job_job_application_url(@job, job_application)
    assert_response :success
  end

  test "applicant cannot view other applicant's application" do
    other_applicant = User.create!(email: "other@example.com", password: "password", password_confirmation: "password", role: "applicant")
    other_applicant.profile.update!(first_name: "Jane", last_name: "Smith", location: "NYC", contact: "+1234567890")
    other_applicant.profile.photo.attach(io: StringIO.new("fake"), filename: "photo.jpg", content_type: "image/jpeg")
    other_applicant.profile.resume.attach(io: StringIO.new("fake"), filename: "resume.pdf", content_type: "application/pdf")
    other_applicant.update!(profile_completed: true)

    job_application = JobApplication.create!(user: other_applicant, job: @job, cover_letter: "Cover letter")
    sign_in @applicant
    get job_job_application_url(@job, job_application)
    assert_redirected_to job_path(@job)
  end
end
