Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  root "competitions#show"

  resource :competition, only: :show

  resources :entries, only: [] do
    resources :selections, only: [ :index, :create ]
  end

  namespace :admin do
    resources :gameweeks, only: [] do
      post :evaluate, on: :member
    end
  end
end
