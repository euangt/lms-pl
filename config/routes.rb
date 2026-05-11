Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :entries, only: [] do
    resources :selections, only: [:index, :create]
  end

  namespace :admin do
    resources :gameweeks, only: [] do
      post :evaluate, on: :member
    end
  end
end
