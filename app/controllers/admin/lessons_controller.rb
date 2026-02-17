module Admin
  class LessonsController < BaseController
    before_action :set_course
    before_action :set_lesson, only: [:show, :update, :destroy]

    def index
      lessons = @course.lessons.order(created_at: :asc).includes(:lesson_sections)
      render json: lessons.map { |l| lesson_json(l) }
    end

    def show
      render json: lesson_json(@lesson)
    end

    def create
      @lesson = @course.lessons.build(lesson_params)
      if @lesson.save
        render json: lesson_json(@lesson), status: :created
      else
        render json: { errors: @lesson.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @lesson.update(lesson_params)
        render json: lesson_json(@lesson)
      else
        render json: { errors: @lesson.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @lesson.destroy
      head :no_content
    end

    private

    def set_course
      @course = Course.find(params[:course_id])
    end

    def set_lesson
      @lesson = @course.lessons.find(params[:id])
    end

    def lesson_params
      params.require(:lesson).permit(:title, :content, :video)
    end

    def lesson_json(lesson)
      sections = lesson.lesson_sections.order(:position).as_json(only: [:id, :lesson_id, :position, :title, :content, :video, :created_at, :updated_at])
      lesson.as_json(only: [:id, :course_id, :title, :content, :video, :created_at, :updated_at]).merge("lesson_sections" => sections)
    end
  end
end
