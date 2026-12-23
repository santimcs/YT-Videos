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
      get :prompts_html
    end
  end

  resources :prompts

  resources :generated_videos do
    collection do
      get :export_csv
      get :export_viewer
    end
  end
end
