require "test_helper"

class JobApplicationTest < ActiveSupport::TestCase
  setup do
    @recruiter = User.create!(email: "recruiter@example.com", password: "password", password_confirmation: "password", role: "recruiter")
    @applicant = User.create!(email: "applicant@example.com", password: "password", password_confirmation: "password", role: "applicant")
    @job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
  end

  test "should not save job application without cover_letter" do
    job_application = JobApplication.new(user: @applicant, job: @job)
    assert_not job_application.valid?
    assert_includes job_application.errors[:cover_letter], "can't be blank"
  end

  test "should not allow duplicate application for same job by same user" do
    JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
    duplicate = JobApplication.new(user: @applicant, job: @job, cover_letter: "Another cover letter")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:user_id], "You have already applied for this job"
  end

  test "should save job application with valid attributes" do
    job_application = JobApplication.new(user: @applicant, job: @job, cover_letter: "Cover letter")
    assert job_application.valid?
  end

  test "default status is pending" do
    job_application = JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
    assert job_application.pending?
  end

  test "can transition to emailed status" do
    job_application = JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
    job_application.emailed!
    assert job_application.emailed?
  end

  test "can transition to rejected status" do
    job_application = JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
    job_application.rejected!
    assert job_application.rejected?
  end
end
