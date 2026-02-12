module Admin
  class LessonsController < BaseController
    before_action :set_course, only: [:index, :create]
    before_action :set_lesson, only: [:show, :update, :destroy]

    def index
      render json: @course.lessons.order(created_at: :asc).as_json(only: [:id, :course_id, :title, :content, :video, :created_at, :updated_at])
    end

    def show
      render json: @lesson.as_json(only: [:id, :course_id, :title, :content, :video, :created_at, :updated_at])
    end

    def create
      @lesson = @course.lessons.build(lesson_params)
      if @lesson.save
        render json: @lesson.as_json(only: [:id, :course_id, :title, :content, :video, :created_at, :updated_at]), status: :created
      else
        render json: { errors: @lesson.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @lesson.update(lesson_params)
        render json: @lesson.as_json(only: [:id, :course_id, :title, :content, :video, :created_at, :updated_at])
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
      @lesson = Lesson.find(params[:id])
    end

    def lesson_params
      params.require(:lesson).permit(:title, :content, :video)
    end
  end
end
