Rails.application.routes.draw do
  # Authentication routes
  post '/auth/register', to: 'authentication#register'
  post '/auth/login', to: 'authentication#login'
  
  # User routes
  get '/users/profile', to: 'users#profile'
  put '/users/profile', to: 'users#update'
  
  # Post routes
  resources :posts do
    collection do
      get :my_posts
    end
  end
  
  # Health check
  get '/health', to: proc { [200, {}, ['OK']] }
end