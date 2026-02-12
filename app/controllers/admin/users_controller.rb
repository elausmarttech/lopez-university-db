module Admin
  class UsersController < BaseController
    before_action :set_user, only: [:show, :update, :destroy]

    def index
      users = User.order(created_at: :desc).includes(:assigned_courses)
      render json: users.map { |u| user_json(u) }
    end

    def show
      render json: user_json(@user)
    end

    def create
      u = User.new(user_params.except(:assigned_course_ids))
      u.role = :user
      if u.save
        assign_courses(u, user_params[:assigned_course_ids])
        render json: user_json(u.reload), status: :created
      else
        render json: { errors: u.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @user.update(user_params.except(:assigned_course_ids))
        assign_courses(@user, user_params[:assigned_course_ids]) if user_params.key?(:assigned_course_ids)
        render json: user_json(@user.reload)
      else
        render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      if @user == current_user
        return render json: { error: "Cannot delete yourself" }, status: :unprocessable_entity
      end
      if @user.admin? && User.admin.count <= 1
        return render json: { error: "Cannot delete the last admin" }, status: :unprocessable_entity
      end
      @user.destroy
      head :no_content
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:email, :first_name, :last_name, :password, :password_confirmation, assigned_course_ids: [])
    end

    def user_json(u)
      u.as_json(only: [:id, :email, :first_name, :last_name, :role, :created_at, :updated_at]).merge(
        "assigned_course_ids" => u.assigned_course_ids
      )
    end

    def assign_courses(user, course_ids)
      ids = Array(course_ids).map(&:to_i).reject(&:zero?)
      user.assigned_course_ids = ids
    end
  end
end
