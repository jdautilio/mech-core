Rails.application.routes.draw do
  namespace :docs do
    resource :v1, only: :show, controller: "v1"
  end

  namespace :api do
    namespace :v1 do
      namespace :auth do
        post   "login",  to: "sessions#create"
        delete "logout", to: "sessions#destroy"
      end

      resources :users, only: [:index, :show, :create, :update, :destroy] do
        resources :roles, only: [:index, :create, :destroy], param: :code, controller: "users/roles"
      end

      resources :vehicles
      resources :service_records
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
