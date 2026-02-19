class LessonsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_course
  before_action :set_lesson

  def show
    return head :not_found unless can_access_course?(@course)
    # Verify lesson belongs to the course
    unless @lesson.course_id == @course.id
      return render json: { error: "Lesson not found in this course" }, status: :not_found
    end
    
    # Check if user can access this lesson (must have completed previous items or it's the next item)
    course_item = CourseItem.find_by(course: @course, item: @lesson)
    unless course_item
      return render json: { error: "Lesson not found in course structure" }, status: :not_found
    end
    
    next_item = @course.next_item_for(current_user)
    completed_ids = @course.completed_item_ids_for(current_user)
    
    # Allow access if: it's the next item (current item) OR user has already completed it
    can_access = (next_item&.id == course_item.id) || completed_ids.include?(course_item.id)
    
    unless can_access
      return render json: { error: "Complete previous items first" }, status: :forbidden
    end
    
    sections = @lesson.lesson_sections.order(:position).as_json(only: [:id, :position, :title, :content, :video])
    payload = @lesson.as_json(only: [:id, :course_id, :title, :content, :video, :created_at, :updated_at]).merge("lesson_sections" => sections)
    payload["completed_section_ids"] = current_user.lesson_section_completions.where(lesson_section: @lesson.lesson_sections).pluck(:lesson_section_id) if @lesson.lesson_sections.any?
    render json: payload
  end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end

  def set_lesson
    @lesson = Lesson.find(params[:id])
  end

  def can_access_course?(course)
    current_user.admin? || current_user.assigned_courses.include?(course)
  end
end
