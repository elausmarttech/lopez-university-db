# frozen_string_literal: true

class Course < ApplicationRecord
  belongs_to :header_image, class_name: "CourseHeaderImage", optional: true

  has_many :lessons, dependent: :destroy
  has_many :quizzes, dependent: :destroy
  has_many :course_items, -> { order(:position) }, dependent: :destroy
  has_many :course_assignments, dependent: :destroy
  has_many :assigned_users, through: :course_assignments, source: :user

  validates :title, presence: true
  validates :description, presence: true

  def next_item_for(user)
    completed_item_ids = user.completions.where(passed: true, course_item_id: course_items.select(:id)).pluck(:course_item_id)
    course_items.where.not(id: completed_item_ids).order(:position).first
  end

  def completed_item_ids_for(user)
    user.completions.where(passed: true, course_item_id: course_items.select(:id)).pluck(:course_item_id)
  end
end
