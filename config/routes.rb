Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions" }
  get "up" => "rails/health#show", as: :rails_health_check

  get "users/me", to: "users#me", as: :current_user
  get "profile", to: "users#me"

  resources :courses, only: [:index, :show] do
    get :current_item, on: :member
    post :complete_lesson, on: :member
    post :complete_lesson_section, on: :member
    resources :lessons, only: [:show]
  end
  resources :quizzes, only: [:show] do
    post :submit, on: :member
  end

  namespace :admin do
    resources :users
    resources :course_header_images, only: [:index], path: "course-header-images"
    resources :courses do
      resources :lessons do
        resources :lesson_sections, only: [:index, :show, :create, :update, :destroy]
      end
      resources :quizzes do
        resources :questions do
          post :reorder, on: :collection
        end
      end
      resources :course_items do
        post :reorder, on: :collection
      end
    end
  end
end
