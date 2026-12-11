require "test_helper"

class JobsControllerTest < ActionDispatch::IntegrationTest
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
  end

  test "should get index" do
    sign_in @recruiter
    get jobs_url
    assert_response :success
  end

  test "should get new" do
    sign_in @recruiter
    get new_job_url
    assert_response :success
  end

  test "should create job" do
    sign_in @recruiter
    assert_difference("Job.count") do
      post jobs_url, params: { job: { title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow } }
    end
    assert_redirected_to job_path(Job.last)
  end

  test "should not create job with invalid attributes" do
    sign_in @recruiter
    assert_no_difference("Job.count") do
      post jobs_url, params: { job: { title: "", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow } }
    end
    assert_response :unprocessable_entity
  end

  test "should show job" do
    job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    sign_in @applicant
    get job_url(job)
    assert_response :success
  end

  test "should get edit for own job" do
    job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    sign_in @recruiter
    get edit_job_url(job)
    assert_response :success
  end

  test "should not get edit for other user's job" do
    other_recruiter = User.create!(email: "other@example.com", password: "password", password_confirmation: "password", role: "recruiter")
    other_recruiter.profile.update!(company_name: "Other Inc", location: "NYC", contact: "+1234567890")
    other_recruiter.profile.photo.attach(io: StringIO.new("fake"), filename: "photo.jpg", content_type: "image/jpeg")
    other_recruiter.update!(profile_completed: true)

    job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: other_recruiter)
    sign_in @recruiter
    get edit_job_url(job)
    assert_redirected_to jobs_path
  end

  test "should update own job" do
    job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    sign_in @recruiter
    patch job_url(job), params: { job: { title: "Senior Developer" } }
    assert_redirected_to job_path(job)
    job.reload
    assert_equal "Senior Developer", job.title
  end

  test "should destroy own job" do
    job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    sign_in @recruiter
    assert_difference("Job.count", -1) do
      delete job_url(job)
    end
    assert_redirected_to jobs_path
  end
end
