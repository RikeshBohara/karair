require "test_helper"

class JobTest < ActiveSupport::TestCase
  setup do
    @recruiter = User.create!(email: "recruiter@example.com", password: "password", password_confirmation: "password", role: "recruiter")
  end

  test "should not save job without title" do
    job = Job.new(description: "Description", location: "New York", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    assert_not job.valid?
    assert_includes job.errors[:title], "can't be blank"
  end

  test "should not save job without description" do
    job = Job.new(title: "Developer", location: "New York", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    assert_not job.valid?
    assert_includes job.errors[:description], "can't be blank"
  end

  test "should not save job without location" do
    job = Job.new(title: "Developer", description: "Description", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    assert_not job.valid?
    assert_includes job.errors[:location], "can't be blank"
  end

  test "should not save job without job_type" do
    job = Job.new(title: "Developer", description: "Description", location: "New York", end_date: Date.tomorrow, user: @recruiter)
    assert_not job.valid?
    assert_includes job.errors[:job_type], "can't be blank"
  end

  test "should not save job with past end_date" do
    job = Job.new(title: "Developer", description: "Description", location: "New York", job_type: "Full-time", end_date: Date.yesterday, user: @recruiter)
    assert_not job.valid?
    assert_includes job.errors[:end_date], "must be in the future"
  end

  test "should save job with valid attributes" do
    job = Job.new(title: "Developer", description: "Description", location: "New York", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    assert job.valid?
  end

  test "active scope returns jobs with future end_date" do
    Job.create!(title: "Active Job", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    Job.create!(title: "Expired Job", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.yesterday, user: @recruiter)
    assert_equal 1, Job.active.count
  end

  test "expired scope returns jobs with past end_date" do
    Job.create!(title: "Active Job", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    Job.create!(title: "Expired Job", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.yesterday, user: @recruiter)
    assert_equal 1, Job.expired.count
  end
end
