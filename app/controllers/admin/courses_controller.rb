module Admin
  class CoursesController < BaseController
    before_action :set_course, only: [:show, :update, :destroy]

    def index
      courses = Course.order(created_at: :desc).includes(:lessons, :quizzes, :course_assignments, :header_image)
      render json: courses.map { |c|
        c.as_json(only: [:id, :title, :description, :default, :created_at, :updated_at, :header_image_id]).merge(
          "lessons_count" => c.lessons.size,
          "quizzes_count" => c.quizzes.size,
          "students_count" => c.course_assignments.size,
          "header_image_url" => c.header_image&.url
        )
      }
    end

    def show
      render json: course_with_items(@course)
    end

    def create
      @course = Course.new(course_params)
      if @course.save
        render json: course_with_items(@course), status: :created
      else
        render json: { errors: @course.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @course.update(course_params)
        render json: course_with_items(@course)
      else
        render json: { errors: @course.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @course.destroy
      head :no_content
    end

    private

    def set_course
      @course = Course.find(params[:id])
    end

    def course_params
      params.require(:course).permit(:title, :description, :default, :header_image_id)
    end

    def course_with_items(course)
      items = course.course_items.includes(:item).order(:position).map do |ci|
        t = ci.item.is_a?(Lesson) ? "Lesson" : "Quiz"
        { id: ci.id, position: ci.position, item_type: ci.item_type, item_id: ci.item_id, item: { title: ci.item.title, type: t } }
      end
      course.as_json(only: [:id, :title, :description, :default, :created_at, :updated_at, :header_image_id]).merge(
        "course_items" => items,
        "header_image_url" => course.header_image&.url
      )
    end
  end
end
