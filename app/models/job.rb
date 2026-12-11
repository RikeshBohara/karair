class Job < ApplicationRecord
  belongs_to :user

  has_many :job_applications, dependent: :destroy
  enum :job_type, { "Full-time": 0, "Part-time": 1, "Contract": 2, "Internship": 3 }

  has_one_attached :image do |attachable|
    attachable.variant :card_image, resize_to_fill: [ 400, 300 ]
  end

  before_destroy :purge_image

  validates :title, presence: true
  validates :description, presence: true
  validates :location, presence: true
  validates :job_type, presence: true
  validates :end_date, presence: true
  validate :end_date_in_future

  scope :active, -> { where("end_date >= ?", Date.current) }
  scope :expired, -> { where("end_date < ?", Date.current) }

  private

  def purge_image
    image.purge_later
  end

  def end_date_in_future
    return if end_date.blank?
    if end_date < Date.current
      errors.add(:end_date, "must be in the future")
    end
  end
end
