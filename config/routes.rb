Rails.application.routes.draw do
  # Devise routes for API
  devise_for :users, controllers: {
    sessions: 'api/v1/sessions'
  }

  # API routes
  namespace :api do
    namespace :v1 do
      # 현재 사용자 정보
      get 'me', to: 'users#me'

      # 리소스 라우트
      resources :users, except: [:new, :edit]
      resources :items, except: [:new, :edit]
      resources :locations, except: [:new, :edit]
      resources :partners, except: [:new, :edit]

      resources :inventories, except: [:new, :edit] do
        member do
          post :adjust
        end
        collection do
          get :by_item
          get :by_location
          get :low_stock
          get :summary
        end
      end

      resources :inbounds, except: [:new, :edit] do
        member do
          post :receive
          post :putaway
          post :complete
        end
      end

      resources :outbounds, except: [:new, :edit] do
        member do
          post :allocate
          post :pick
          post :pack
          post :ship
        end
      end

      resources :transfers, except: [:new, :edit] do
        member do
          post :start
          post :complete
          post :cancel
          post :execute
        end
      end

      resources :cycle_counts, except: [:new, :edit] do
        member do
          post :start
          post :complete
          post :cancel
        end
      end

      resources :cycle_count_lines, only: [:update] do
        member do
          post :count
        end
      end

      resources :returns, except: [:new, :edit] do
        member do
          post :receive
          post :inspect
          post :complete
          post :cancel
        end
      end

      resources :return_lines, only: [:update] do
        member do
          post :receive
          post :inspect_line
        end
      end

      resources :adjustments, except: [:new, :edit] do
        member do
          post :approve
          post :reject
        end
        collection do
          get :pending_approval
        end
      end

      # Dashboard
      get 'dashboard', to: 'dashboard#index'
      get 'dashboard/inbound_summary', to: 'dashboard#inbound_summary'
      get 'dashboard/outbound_summary', to: 'dashboard#outbound_summary'
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # SPA entry point - Vue 앱 렌더링
  root "home#index"

  # 모든 프론트엔드 라우트를 Vue Router에 위임
  get '*path', to: 'home#index', constraints: ->(request) {
    !request.xhr? && request.format.html?
  }
end
