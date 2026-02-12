# frozen_string_literal: true

class Question < ApplicationRecord
  belongs_to :quiz

  enum :question_type, { multiple_choice: 0, true_false: 1 }

  validates :body, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :correct_answer, presence: true
  validate :multiple_choice_options_present, if: :multiple_choice?
  validate :multiple_choice_correct_option, if: :multiple_choice?
  validate :true_false_correct_answer, if: :true_false?

  def options_for_display
    if multiple_choice?
      { a: option_a, b: option_b, c: option_c, d: option_d }.compact
    else
      { true: "True", false: "False" }
    end
  end

  def correct?(answer)
    correct_answer.to_s.downcase == answer.to_s.downcase.strip
  end

  private

  def multiple_choice_options_present
    return if option_a.present? && option_b.present? && option_c.present? && option_d.present?

    errors.add(:base, "Multiple choice questions must have options a, b, c, and d")
  end

  def multiple_choice_correct_option
    return if %w[a b c d].include?(correct_answer.to_s.downcase)

    errors.add(:correct_answer, "must be a, b, c, or d for multiple choice questions")
  end

  def true_false_correct_answer
    return if %w[true false].include?(correct_answer.to_s.downcase)

    errors.add(:correct_answer, "must be true or false for true/false questions")
  end
end
