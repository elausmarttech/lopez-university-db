# frozen_string_literal: true

class LessonSection < ApplicationRecord
  belongs_to :lesson
  has_many :lesson_section_completions, dependent: :destroy

  validates :title, presence: true
  validates :content, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
