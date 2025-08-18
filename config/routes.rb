# config/routes.rb
require "sidekiq/web"

Rails.application.routes.draw do
  # API routes
  resources :items, only: [:index, :create] do
    post :queue,  on: :member          # POST /items/:id/queue
    post :fanout, on: :collection      # POST /items/fanout?batch=100
  end

  Sidekiq::Web.use Rack::Session::Cookie,
                   key: "_sidekiq.session",
                   same_site: true,
                   secure: Rails.env.production?,
                   httponly: true,
                   secret: Rails.application.secret_key_base
  mount Sidekiq::Web => "/sidekiq"
end