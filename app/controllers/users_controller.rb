class UsersController < ApplicationController
  before_action :authenticate_user!

  # Current user / profile: for header "Hello! [First Name]" and profile page.
  # GET /users/me or GET /profile — same JWT auth as rest of app.
  def me
    render json: {
      user: {
        id: current_user.id,
        email: current_user.email,
        first_name: current_user.first_name,
        last_name: current_user.last_name,
        role: current_user.role_before_type_cast
      }
    }
  end
end
