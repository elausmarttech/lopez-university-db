class CoursesController < ApplicationController
  before_action :authenticate_user!

  def index
    courses = courses_visible_to_current_user
    render json: courses.map { |c| course_list_item(c) }
  end

  def show
    course = Course.includes(:header_image).find(params[:id])
    return head :not_found unless can_access_course?(course)
    items = course.course_items.includes(item: :lesson_sections).order(:position)
    completed_ids = course.completed_item_ids_for(current_user)
    completed_section_ids_by_lesson = completed_section_ids_by_lesson_for(items)
    render json: course_show_json(course, items, completed_ids, completed_section_ids_by_lesson)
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

    lesson = course_item.item
    if lesson.lesson_sections.any?
      return render json: { error: "This lesson has sections; complete them individually" }, status: :unprocessable_entity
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

  def complete_lesson_section
    course = Course.find(params[:id])
    return head :not_found unless can_access_course?(course)
    course_item_id = params.require(:course_item_id)
    lesson_section_id = params.require(:lesson_section_id)
    course_item = course.course_items.find(course_item_id)

    unless course_item.item_type == "Lesson"
      return render json: { error: "This item is not a lesson" }, status: :unprocessable_entity
    end

    lesson = course_item.item
    if lesson.lesson_sections.empty?
      return render json: { error: "This lesson has no sections; use complete_lesson" }, status: :unprocessable_entity
    end

    lesson_section = lesson.lesson_sections.find(lesson_section_id)

    next_item = course.next_item_for(current_user)
    if next_item&.id != course_item.id
      return render json: { error: "Complete previous items first" }, status: :forbidden
    end

    completed_section_ids = current_user.lesson_section_completions.where(lesson_section: lesson.lesson_sections).pluck(:lesson_section_id)
    previous_sections = lesson.lesson_sections.where("position < ?", lesson_section.position).pluck(:id)
    unless previous_sections.all? { |id| completed_section_ids.include?(id) }
      return render json: { error: "Complete previous sections first" }, status: :forbidden
    end

    section_completion = current_user.lesson_section_completions.find_or_initialize_by(lesson_section: lesson_section)
    section_completion.completed_at = Time.current
    unless section_completion.save
      return render json: { errors: section_completion.errors.full_messages }, status: :unprocessable_entity
    end

    completed_section_ids = current_user.lesson_section_completions.where(lesson_section: lesson.lesson_sections).pluck(:lesson_section_id)
    all_section_ids = lesson.lesson_sections.pluck(:id)
    lesson_complete = (all_section_ids - completed_section_ids).empty?
    if lesson_complete
      completion = current_user.completions.find_or_initialize_by(course_item: course_item)
      completion.completed_at = Time.current
      completion.passed = true
      completion.save!
    end

    next_section = nil
    unless lesson_complete
      completed_set = current_user.lesson_section_completions.where(lesson_section: lesson.lesson_sections).pluck(:lesson_section_id).to_set
      next_section = lesson.lesson_sections.order(:position).find { |s| !completed_set.include?(s.id) }
      next_section = next_section&.as_json(only: [:id, :position, :title, :content, :video])
    end

    next_course_item = lesson_complete ? course.next_item_for(current_user) : nil
    render json: {
      message: "Section completed",
      next_section: next_section,
      lesson_complete: lesson_complete,
      next_item: next_course_item ? current_item_json(next_course_item) : nil,
      course_complete: lesson_complete && next_course_item.nil?
    }
  end

  private

  def courses_visible_to_current_user
    scope = current_user.admin? ? Course.all : current_user.assigned_courses
    scope.order(created_at: :desc).includes(:header_image)
  end

  def can_access_course?(course)
    current_user.admin? || current_user.assigned_courses.include?(course)
  end

  def course_list_item(course)
    completed = course.completed_item_ids_for(current_user).size
    total = course.course_items.count
    course.as_json(only: [:id, :title, :description, :default]).merge(
      "progress" => (total.positive? ? { "completed" => completed, "total" => total } : nil),
      "header_image_url" => course.header_image&.url
    )
  end

  def course_show_json(course, items, completed_ids, completed_section_ids_by_lesson = {})
    items_data = items.map do |ci|
      item_data = {
        id: ci.id,
        position: ci.position,
        item_type: ci.item_type,
        item_id: ci.item_id,
        title: ci.item.title,
        completed: completed_ids.include?(ci.id)
      }
      # Include lesson content, video, sections, and completed_section_ids for lessons
      if ci.item.is_a?(Lesson)
        item_data["content"] = ci.item.content
        item_data["video"] = ci.item.video
        item_data["lesson_sections"] = ci.item.lesson_sections.order(:position).as_json(only: [:id, :position, :title, :content, :video])
        item_data["completed_section_ids"] = completed_section_ids_by_lesson[ci.item.id] || [] if ci.item.lesson_sections.any?
      end
      item_data
    end
    next_item = course.next_item_for(current_user)
    course.as_json(only: [:id, :title, :description, :default]).merge(
      "course_items" => items_data,
      "next_item" => next_item ? { id: next_item.id, item_type: next_item.item_type, item_id: next_item.item_id, title: next_item.item.title } : nil,
      "header_image_url" => course.header_image&.url
    )
  end

  def completed_section_ids_for_lesson(lesson)
    return [] unless lesson.lesson_sections.any?
    current_user.lesson_section_completions.where(lesson_section: lesson.lesson_sections).pluck(:lesson_section_id)
  end

  def completed_section_ids_by_lesson_for(items)
    lesson_ids = items.select { |ci| ci.item.is_a?(Lesson) }.map { |ci| ci.item.id }.uniq
    return {} if lesson_ids.empty?
    current_user.lesson_section_completions.joins(:lesson_section).where(lesson_sections: { lesson_id: lesson_ids }).pluck("lesson_sections.lesson_id", :lesson_section_id).group_by(&:first).transform_values { |pairs| pairs.map(&:second) }
  end

  def current_item_json(item)
    lesson_payload = if item.item.is_a?(Lesson)
      payload = item.item.as_json(only: [:id, :title, :content, :video]).merge(
        "lesson_sections" => item.item.lesson_sections.order(:position).as_json(only: [:id, :position, :title, :content, :video])
      )
      payload["completed_section_ids"] = completed_section_ids_for_lesson(item.item) if item.item.lesson_sections.any?
      payload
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
