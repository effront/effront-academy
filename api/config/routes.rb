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

      post "csp_reports", to: "csp_reports#create"

      # Lista de espera (publico, sem auth): lead que chegou sem convite.
      post "waitlist", to: "waitlist#create"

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

      # Segundo cerebro: notas do aluno (dado privado, dono-only).
      resources :notes, only: %i[index show create update destroy] do
        collection do
          get :suggest
          get :resolve
          get :daily
          put "daily", action: :upsert_daily, as: :upsert_daily
          get :export
        end
        member do
          get :backlinks
          patch :archive
          patch :unarchive
        end
      end
      get "lessons/:hashid/note", to: "notes#for_lesson"
      put "lessons/:hashid/note", to: "notes#upsert_for_lesson"
      get "lessons/:hashid/backlinks", to: "notes#lesson_backlinks"

      get "cerebro/graph", to: "cerebro#graph"

      resources :enrollments, only: [:index]

      resources :challenges, param: :slug, only: %i[index show] do
        member do
          post :start
          post :stop
          get :session
          post :submit
        end
      end

      get :recommendations, to: "recommendations#index"

      get :search, to: "search#index"

      resource :me, only: %i[show update], controller: "me" do
        post :send_password_reset, on: :member
        patch :update_email, on: :member
        post :activate_freeze, on: :member
      end
      resource :subscription, only: [:show], controller: "subscriptions"
      resource :avatar, only: %i[create destroy]
      get "progress/summary", to: "progress#summary"
      resource :progress, only: %i[show update], controller: "progress"

      resources :quizzes, only: [:show], param: :hashid do
        resources :attempts, only: %i[create index], controller: "quiz_attempts"
      end

      resources :certifications, param: :slug, only: %i[index show] do
        collection do
          get :verify
        end
        member do
          get :eligibility
        end
      end
      resources :exam_vouchers, param: :code, only: %i[index show]
      resource :exam, only: [] do
        get :current
        get :history
        post :start
        post :submit_flag
        post :upload_report
        get :flags
        get :lab_status
        post :lab_reset
        post :retake
        get :report_template
      end

      resources :voucher_orders, only: [:create] do
        member do
          get :status
        end
      end

      resources :content_packs, only: %i[index show], param: :id

      resources :certificates, only: %i[index show], param: :code
      resources :xp_events, only: [:index]
      resources :ranking, only: [:index] do
        collection do
          get :me
        end
      end

      scope :labs, controller: "labs" do
        get :templates
        get :filters
        post "vpn/setup", action: :vpn_setup
        get "vpn/config", action: :vpn_config
        get "vpn/status", action: :vpn_status
        post "sessions", action: :create, as: :lab_sessions
        get "sessions/active", action: :active, as: :lab_sessions_active
        get "sessions/:id", action: :show, as: :lab_session
        get "sessions/:id/terminal", action: :terminal, as: :lab_session_terminal
        delete "sessions/:id", action: :destroy
        post "sessions/:id/extend", action: :extend_time, as: :lab_session_extend
      end

      get "u/:username", to: "profiles#show", as: :profile
      get "tools/:tool/release", to: "tools#release", as: :tool_release

      namespace :admin do
        resources :waitlist_entries, only: [:index] do
          member do
            post :invite
            post :reject
          end
        end
        resources :users, only: %i[index show update]
        resources :learning_paths, param: :slug
        resources :course_modules, param: :slug
        resources :lessons, param: :hashid
        resources :certifications, param: :slug, only: %i[index show create update] do
          collection do
            get :stats
          end
        end
        resources :exam_vouchers, only: [:index] do
          collection do
            post :grant
          end
        end
        resources :exam_attempts, only: %i[index show] do
          member do
            patch :grade
            get :report
          end
        end
        resources :exam_environments, only: %i[index show create update]
        resources :import_runs, only: %i[index show create]
        resources :content_packs, param: :id do
          resources :content_pack_versions, only: %i[index show create], param: :id
        end
        resources :content_pack_keys, only: %i[index create], param: :id do
          member do
            patch :revoke
          end
        end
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
      post "webhooks/propay", to: "webhooks#propay"
    end
  end
end
