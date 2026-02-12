# frozen_string_literal: true

module Admin
  class QuestionsController < BaseController
    before_action :set_quiz, only: [:index, :create, :reorder]
    before_action :set_question, only: [:show, :update, :destroy]

    def index
      @questions = @quiz.questions.order(:position)
      render json: @questions.as_json(only: %i[id position body question_type option_a option_b option_c option_d correct_answer])
    end

    def show
      render json: @question.as_json(only: %i[id quiz_id position body question_type option_a option_b option_c option_d correct_answer])
    end

    def create
      @question = @quiz.questions.build(question_params)
      @question.position = next_position if @question.position.nil?
      if @question.save
        render json: @question.as_json(only: %i[id quiz_id position body question_type option_a option_b option_c option_d correct_answer]), status: :created
      else
        render json: { errors: @question.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @question.update(question_params)
        render json: @question.as_json(only: %i[id quiz_id position body question_type option_a option_b option_c option_d correct_answer])
      else
        render json: { errors: @question.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @question.destroy
      head :no_content
    end

    def reorder
      positions = params.require(:order).map(&:to_i)
      questions = @quiz.questions.where(id: positions)
      questions.each do |q|
        new_pos = positions.index(q.id)
        q.update!(position: new_pos) if new_pos
      end
      @questions = @quiz.questions.order(:position)
      render json: @questions.as_json(only: %i[id position body question_type option_a option_b option_c option_d correct_answer])
    end

    private

    def set_quiz
      @quiz = Quiz.find(params[:quiz_id])
    end

    def set_question
      @question = Question.find(params[:id])
    end

    def question_params
      params.require(:question).permit(:position, :body, :question_type, :option_a, :option_b, :option_c, :option_d, :correct_answer)
    end

    def next_position
      @quiz.questions.maximum(:position).to_i + 1
    end
  end
end
