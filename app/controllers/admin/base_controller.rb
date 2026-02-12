module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :ensure_admin

    private

    def ensure_admin
      head :forbidden unless current_user.admin?
    end
  end
end
