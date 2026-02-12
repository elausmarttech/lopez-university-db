module Admin
  class CourseItemsController < BaseController
    before_action :set_course, only: [:index, :create, :reorder]
    before_action :set_course_item, only: [:show, :update, :destroy]

    def index
      @course_items = @course.course_items.includes(:item).order(:position)
      render json: @course_items.map { |ci| course_item_json(ci) }
    end

    def show
      render json: course_item_json(@course_item)
    end

    def create
      @course_item = @course.course_items.build(course_item_params)
      @course_item.position = next_position if @course_item.position.nil?
      if @course_item.save
        render json: course_item_json(@course_item), status: :created
      else
        render json: { errors: @course_item.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @course_item.update(course_item_params)
        render json: course_item_json(@course_item)
      else
        render json: { errors: @course_item.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @course_item.destroy
      head :no_content
    end

    def reorder
      positions = params.require(:order).map(&:to_i)
      items = @course.course_items.where(id: positions)
      items.each do |item|
        new_pos = positions.index(item.id)
        item.update!(position: new_pos) if new_pos
      end
      @course_items = @course.course_items.includes(:item).order(:position)
      render json: @course_items.map { |ci| course_item_json(ci) }
    end

    private

    def set_course
      @course = Course.find(params[:course_id])
    end

    def set_course_item
      @course_item = CourseItem.find(params[:id])
    end

    def course_item_params
      params.require(:course_item).permit(:item_type, :item_id, :position)
    end

    def next_position
      @course.course_items.maximum(:position).to_i + 1
    end

    def course_item_json(ci)
      {
        id: ci.id,
        course_id: ci.course_id,
        position: ci.position,
        item_type: ci.item_type,
        item_id: ci.item_id,
        item: ci.item.is_a?(Lesson) ? { title: ci.item.title, type: "Lesson" } : { title: ci.item.title, type: "Quiz" }
      }
    end
  end
end
