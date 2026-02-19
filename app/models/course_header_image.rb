# frozen_string_literal: true

class CourseHeaderImage < ApplicationRecord
  has_many :courses, dependent: :nullify

  validates :google_drive_file_id, presence: true

  # Direct link to view the image (use in <img src="...">)
  def url
    return nil if google_drive_file_id.blank?
    "https://drive.google.com/uc?export=view&id=#{google_drive_file_id}"
  end
end
