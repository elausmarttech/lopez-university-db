# frozen_string_literal: true

class Lesson < ApplicationRecord
  belongs_to :course
  has_many :course_items, as: :item, dependent: :destroy

  validates :title, presence: true
  validates :content, presence: true
end
