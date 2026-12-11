require "test_helper"

class NotificationTest < ActiveSupport::TestCase
  setup do
    @recruiter = User.create!(email: "recruiter@example.com", password: "password", password_confirmation: "password", role: "recruiter")
    @applicant = User.create!(email: "applicant@example.com", password: "password", password_confirmation: "password", role: "applicant")
    @job = Job.create!(title: "Developer", description: "Desc", location: "NYC", job_type: "Full-time", end_date: Date.tomorrow, user: @recruiter)
    @job_application = JobApplication.create!(user: @applicant, job: @job, cover_letter: "Cover letter")
  end

  test "should create notification" do
    notification = Notification.new(
      recipient: @recruiter,
      actor: @applicant,
      notifiable: @job_application,
      message: "Test message"
    )
    assert notification.save
  end

  test "unread scope returns unread notifications" do
    Notification.create!(recipient: @recruiter, actor: @applicant, notifiable: @job_application, message: "Unread")
    Notification.create!(recipient: @recruiter, actor: @applicant, notifiable: @job_application, message: "Read", read_at: Time.current)
    assert_equal 1, @recruiter.notifications.unread.count
  end

  test "read_at timestamp marks notification as read" do
    notification = Notification.create!(recipient: @recruiter, actor: @applicant, notifiable: @job_application, message: "Test")
    assert_nil notification.read_at
    notification.update!(read_at: Time.current)
    assert_not_nil notification.read_at
  end
end
