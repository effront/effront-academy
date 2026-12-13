# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  devise_for :users,
             path: "api/v1/users",
             controllers: {
               sessions: "api/v1/sessions",
               registrations: "api/v1/registrations",
               passwords: "api/v1/passwords",
               confirmations: "api/v1/confirmations"
             }

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
      get "health/detailed", to: "health#detailed"

      resources :learning_paths, only: %i[index show], param: :slug do
        member do
          post :enroll
          get :progress
          get :certificate
          post :certificate
        end
      end

      resources :lessons, only: [:show], param: :hashid do
        member do
          post :complete
          post "tasks/submit", to: "task_submissions#submit", as: :task_submit
          get "tasks/progress", to: "task_submissions#progress", as: :task_progress
        end
      end

      resources :enrollments, only: [:index]

      get :search, to: "search#index"

      resource :me, only: %i[show update], controller: "me" do
        post :send_password_reset, on: :member
        patch :update_email, on: :member
        post :activate_freeze, on: :member
      end
      resource :subscription, only: [:show], controller: "subscriptions"
      resource :avatar, only: %i[create destroy]
      resource :progress, only: %i[show update], controller: "progress"

      resources :quizzes, only: [:show], param: :hashid do
        resources :attempts, only: %i[create index], controller: "quiz_attempts"
      end

      resources :certificates, only: %i[index show], param: :code
      resources :xp_events, only: [:index]
      resources :ranking, only: [:index] do
        collection do
          get :me
        end
      end

      scope :labs, controller: "labs" do
        get :templates
        post "vpn/setup", action: :vpn_setup
        get "vpn/config", action: :vpn_config
        get "vpn/status", action: :vpn_status
        post "sessions", action: :create, as: :lab_sessions
        get "sessions/active", action: :active, as: :lab_sessions_active
        get "sessions/:id", action: :show, as: :lab_session
        delete "sessions/:id", action: :destroy
        post "sessions/:id/extend", action: :extend_time, as: :lab_session_extend
      end

      get "u/:username", to: "profiles#show", as: :profile
      get "tools/:tool/release", to: "tools#release", as: :tool_release

      namespace :admin do
        resources :users, only: %i[index show update]
        resources :learning_paths, param: :slug
        resources :course_modules, param: :slug
        resources :lessons, param: :hashid
        resources :import_runs, only: %i[index show create]
        resources :audit_events, only: [:index]
        resources :entitlements
        resources :lab_templates
        resources :lab_sessions, only: %i[index destroy]
        resources :invite_codes, only: %i[index create] do
          member do
            patch :revoke
          end
        end
      end

      post "webhooks/github", to: "webhooks#github"
      post "webhooks/hotmart", to: "webhooks#hotmart"
      post "webhooks/kiwify", to: "webhooks#kiwify"
    end
  end
end
