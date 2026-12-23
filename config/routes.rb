Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :projects, only: [:create] do
        resources :tasks, only: [:index]
      end
      resources :tasks, only: [:update]
    end
  end
end
