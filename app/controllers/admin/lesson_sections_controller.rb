# frozen_string_literal: true

module Admin
  class LessonSectionsController < BaseController
    before_action :set_course
    before_action :set_lesson
    before_action :set_lesson_section, only: [:show, :update, :destroy]

    def index
      render json: @lesson.lesson_sections.order(:position).as_json(only: [:id, :lesson_id, :position, :title, :content, :video, :created_at, :updated_at])
    end

    def show
      render json: @lesson_section.as_json(only: [:id, :lesson_id, :position, :title, :content, :video, :created_at, :updated_at])
    end

    def create
      section = @lesson.lesson_sections.build(lesson_section_params)
      if section.save
        render json: section.as_json(only: [:id, :lesson_id, :position, :title, :content, :video, :created_at, :updated_at]), status: :created
      else
        render json: { errors: section.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @lesson_section.update(lesson_section_params)
        render json: @lesson_section.as_json(only: [:id, :lesson_id, :position, :title, :content, :video, :created_at, :updated_at])
      else
        render json: { errors: @lesson_section.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @lesson_section.destroy
      head :no_content
    end

    private

    def set_course
      @course = Course.find(params[:course_id])
    end

    def set_lesson
      @lesson = @course.lessons.find(params[:lesson_id])
    end

    def set_lesson_section
      @lesson_section = @lesson.lesson_sections.find(params[:id])
    end

    def lesson_section_params
      params.require(:lesson_section).permit(:position, :title, :content, :video)
    end
  end
end
