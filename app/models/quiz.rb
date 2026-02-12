# frozen_string_literal: true

class Quiz < ApplicationRecord
  belongs_to :course
  has_many :questions, -> { order(:position) }, dependent: :destroy
  has_many :course_items, as: :item, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy

  validates :title, presence: true
end
