# frozen_string_literal: true

class Completion < ApplicationRecord
  belongs_to :user
  belongs_to :course_item

  validates :completed_at, presence: true
  validates :passed, inclusion: { in: [ true, false ] }
  validates :course_item_id, uniqueness: { scope: :user_id }
end
