class Notification < ApplicationRecord
  belongs_to :recipient, class_name: "User"
  belongs_to :actor, class_name: "User"
  belongs_to :notifiable, polymorphic: true

  scope :unread, -> { where(read_at: nil) }

  after_create_commit :broadcast_notification

  private

  def broadcast_notification
    NotificationChannel.broadcast_to(
      recipient,
      {
        id: id,
        message: message,
        notifiable_type: notifiable_type,
        notifiable_id: notifiable_id,
        created_at: created_at,
        read_at: read_at
      }
    )
  end
end
