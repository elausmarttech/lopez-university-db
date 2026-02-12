# frozen_string_literal: true

class CourseItem < ApplicationRecord
  belongs_to :course
  belongs_to :item, polymorphic: true
  has_many :completions, dependent: :destroy

  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :item_type, inclusion: { in: %w[Lesson Quiz] }
end
