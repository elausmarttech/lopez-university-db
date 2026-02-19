# frozen_string_literal: true

module Admin
  class CourseHeaderImagesController < BaseController
    def index
      images = CourseHeaderImage.order(:id)
      render json: images.map { |img|
        {
          id: img.id,
          google_drive_file_id: img.google_drive_file_id,
          label: img.label.presence || "Header #{img.id}",
          url: img.url
        }
      }
    end
  end
end
