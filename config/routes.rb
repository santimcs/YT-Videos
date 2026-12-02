Rails.application.routes.draw do
  root 'channels#index'

  resources :channels do
    collection do
      post :lookup
    end

    member do
      post :sync
      patch :toggle_archive
    end
  end

  resources :categories

  resources :videos do
    collection do
      post :lookup
    end

    member do
      post :sync
    end
  end

  resources :prompts
end
