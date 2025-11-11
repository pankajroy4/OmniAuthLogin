Rails.application.routes.draw do
  devise_for :users, controllers: {
                       registrations: "users/registrations",
                       sessions: "users/sessions",
                       passwords: "users/passwords",
                       confirmations: "users/confirmations",
                       omniauth_callbacks: "users/omniauth_callbacks"
                     }

  devise_scope :user do
    authenticated :user do
      root to: "welcome#index", as: :authenticated_root
    end

    unauthenticated do
    root to: "users/sessions#new", as: :unauthenticated_root
    end
  end
end
