module Admin
  class QuizzesController < BaseController
    before_action :set_course, only: [:index, :create]
    before_action :set_quiz, only: [:show, :update, :destroy]

    def index
      render json: @course.quizzes.order(created_at: :asc).as_json(only: [:id, :course_id, :title, :created_at, :updated_at])
    end

    def show
      q = @quiz.as_json(only: [:id, :course_id, :title, :created_at, :updated_at])
      q["questions"] = @quiz.questions.order(:position).as_json(only: [:id, :position, :body, :question_type, :option_a, :option_b, :option_c, :option_d, :correct_answer])
      render json: q
    end

    def create
      @quiz = @course.quizzes.build(quiz_params)
      if @quiz.save
        render json: @quiz.as_json(only: [:id, :course_id, :title, :created_at, :updated_at]), status: :created
      else
        render json: { errors: @quiz.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @quiz.update(quiz_params)
        render json: @quiz.as_json(only: [:id, :course_id, :title, :created_at, :updated_at])
      else
        render json: { errors: @quiz.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @quiz.destroy
      head :no_content
    end

    private

    def set_course
      @course = Course.find(params[:course_id])
    end

    def set_quiz
      @quiz = Quiz.find(params[:id])
    end

    def quiz_params
      params.require(:quiz).permit(:title)
    end
  end
end
