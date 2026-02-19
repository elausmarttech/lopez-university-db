# frozen_string_literal: true

class LessonSectionCompletion < ApplicationRecord
  belongs_to :user
  belongs_to :lesson_section

  validates :completed_at, presence: true
  validates :lesson_section_id, uniqueness: { scope: :user_id }
end
