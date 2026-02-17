class CoursesController < ApplicationController
  before_action :authenticate_user!

  def index
    courses = courses_visible_to_current_user
    render json: courses.map { |c| course_list_item(c) }
  end

  def show
    course = Course.find(params[:id])
    return head :not_found unless can_access_course?(course)
    items = course.course_items.includes(item: :lesson_sections).order(:position)
    completed_ids = course.completed_item_ids_for(current_user)
    render json: course_show_json(course, items, completed_ids)
  end

  def current_item
    course = Course.find(params[:id])
    return head :not_found unless can_access_course?(course)
    item = course.next_item_for(current_user)
    if item.nil?
      return render json: { message: "Course complete", course_complete: true }
    end
    render json: current_item_json(item)
  end

  def complete_lesson
    course = Course.find(params[:id])
    return head :not_found unless can_access_course?(course)
    course_item_id = params.require(:course_item_id)
    course_item = course.course_items.find(course_item_id)

    unless course_item.item_type == "Lesson"
      return render json: { error: "This item is not a lesson" }, status: :unprocessable_entity
    end

    next_item = course.next_item_for(current_user)
    if next_item&.id != course_item.id
      return render json: { error: "Complete items in order" }, status: :unprocessable_entity
    end

    completion = current_user.completions.find_or_initialize_by(course_item_id: course_item.id)
    completion.completed_at = Time.current
    completion.passed = true
    if completion.save
      next_item = course.next_item_for(current_user)
      render json: { message: "Lesson completed", next_item: next_item ? current_item_json(next_item) : nil, course_complete: next_item.nil? }
    else
      render json: { errors: completion.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def courses_visible_to_current_user
    if current_user.admin?
      Course.order(created_at: :desc)
    else
      current_user.assigned_courses.order(created_at: :desc)
    end
  end

  def can_access_course?(course)
    current_user.admin? || current_user.assigned_courses.include?(course)
  end

  def course_list_item(course)
    completed = course.completed_item_ids_for(current_user).size
    total = course.course_items.count
    course.as_json(only: [:id, :title, :description, :default]).merge(
      "progress" => (total.positive? ? { "completed" => completed, "total" => total } : nil)
    )
  end

  def course_show_json(course, items, completed_ids)
    items_data = items.map do |ci|
      item_data = {
        id: ci.id,
        position: ci.position,
        item_type: ci.item_type,
        item_id: ci.item_id,
        title: ci.item.title,
        completed: completed_ids.include?(ci.id)
      }
      # Include lesson content, video, and sections (1.1, 1.2, …) for all lessons
      if ci.item.is_a?(Lesson)
        item_data["content"] = ci.item.content
        item_data["video"] = ci.item.video
        item_data["lesson_sections"] = ci.item.lesson_sections.order(:position).as_json(only: [:id, :position, :title, :content, :video])
      end
      item_data
    end
    next_item = course.next_item_for(current_user)
    course.as_json(only: [:id, :title, :description, :default]).merge(
      "course_items" => items_data,
      "next_item" => next_item ? { id: next_item.id, item_type: next_item.item_type, item_id: next_item.item_id, title: next_item.item.title } : nil
    )
  end

  def current_item_json(item)
    lesson_payload = if item.item.is_a?(Lesson)
      item.item.as_json(only: [:id, :title, :content, :video]).merge(
        "lesson_sections" => item.item.lesson_sections.order(:position).as_json(only: [:id, :position, :title, :content, :video])
      )
    else
      { id: item.item.id, title: item.item.title }
    end
    {
      id: item.id,
      course_id: item.course_id,
      position: item.position,
      item_type: item.item_type,
      item_id: item.item_id,
      item: lesson_payload
    }
  end
end
