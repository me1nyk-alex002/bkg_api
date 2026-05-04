# frozen_string_literal: true

Rails.application.routes.draw do
  with_admin_auth = lambda do |app|
    Rack::Builder.new do
      unless Rails.env.local?
        use Rack::Auth::Basic do |username, password|
          ActiveSupport::SecurityUtils.secure_compare(Digest::SHA256.hexdigest(username), Digest::SHA256.hexdigest(RCreds.fetch(:admin, :username))) &
            ActiveSupport::SecurityUtils.secure_compare(Digest::SHA256.hexdigest(password), Digest::SHA256.hexdigest(RCreds.fetch(:admin, :password)))
        end
      end
      run app
    end
  end

  constraints format: :json do
    devise_for :users,
               path: '/api/v1/users/',
               controllers: { sessions: 'api/devise/sessions',
                              passwords: 'api/devise/passwords',
                              registrations: 'api/devise/registrations',
                              invitations: 'api/devise/invitations' }
  end

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :users, only: %i[] do
        collection do
          get :profile
          patch :profile, to: 'users#update_profile'
        end
      end
    end
  end
  mount MaintenanceTasks::Engine, at: '/maintenance_tasks'
  mount Motor::Admin => '/motor_admin'
  mount with_admin_auth.call(MissionControl::Jobs::Engine), at: '/jobs'
  mount with_admin_auth.call(SolidCacheDashboard::Engine) => '/solid-cache'
  root to: 'development_pages#home'

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :users, only: %i[] do
        collection do
          get :profile
          patch :profile, to: 'users#update_profile'
        end
      end
    end
  end
  get '/api/docs', to: 'apidocs#index'
  with_admin_auth = lambda do |app|
    Rack::Builder.new do
      use Rack::Auth::Basic do |username, password|
        ActiveSupport::SecurityUtils.secure_compare(Digest::SHA256.hexdigest(username), Digest::SHA256.hexdigest(RCreds.fetch(:admin, :username))) &
          ActiveSupport::SecurityUtils.secure_compare(Digest::SHA256.hexdigest(password), Digest::SHA256.hexdigest(RCreds.fetch(:admin, :password)))
      end
      run app
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check
  mount with_admin_auth.call(MaintenanceTasks::Engine), at: '/maintenance_tasks'

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
