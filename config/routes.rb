Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root to: "songs#index"

  resources :songs, only: %i[index show]
  get "/events" => "events#index"

  namespace :api do
    namespace :v1 do
      resources :song_events, only: [] do
        collection do
          post :track_playback
        end
      end
    end
  end
end
