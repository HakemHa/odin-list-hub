Rails.application.routes.draw do
  get "users/index"
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  resources :users, only: [ :index ]
  resources :lists, only: [ :create ]
  resources :posts, only: [ :create, :update ]
  resources :comments, only: [ :create ]
  get "/users/my_lists", to: "users#my_lists", as: "my_lists"
  get "/users/list", to: "users#list", as: "view_list"
  get "/users/post", to: "users#post", as: "view_post"
  get "users/user", to: "users#user", as: "view_user"
  get "/search", to: "users#search", as: "search"
  get "/add_form", to: "lists#add_form", as: "add_form"
  get "/new_content", to: "lists#new_content", as: "new_content"
  post "/create_and_add", to: "lists#create_and_add", as: "create_and_add"

  get "lists/:id/hierarchy", to: "lists#hierarchy"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root to: redirect("/users/sign_in")\

  # Letter opener route
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
end
