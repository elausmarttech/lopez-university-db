# frozen_string_literal: true

class QuizAttempt < ApplicationRecord
  PASSING_PERCENTAGE = 70

  belongs_to :user
  belongs_to :quiz

  validates :score, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :passed, inclusion: { in: [ true, false ] }

  before_validation :set_passed, on: :create

  private

  def set_passed
    self.passed = score >= PASSING_PERCENTAGE if score.present?
  end
end
