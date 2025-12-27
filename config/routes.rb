Rails.application.routes.draw do
  # Configuração do Devise (Login/Logout/Senha)
  # Colocamos fora das restrições para funcionar em qualquer URL
  devise_for :users

  # --- ÁREA PÚBLICA (Landing Page) ---
  # Precisamos permitir acesso à home sem estar logado
  root to: 'pages#home'
  get 'demonstration', to: 'pages#demonstration', as: :demonstration
  resources :leads, only: [:create]

  # --- ÁREA DA MATRIZ (HQ) ---
  namespace :headquarters do
    root to: 'dashboard#index'
    resources :leads, only: [:index, :show, :update, :destroy]
    resources :supply_items
    resources :supply_orders, only: [:index, :show] do
      member do
        patch :approve
        patch :cancel
        patch :ship
        patch :generate_payment 
        patch :confirm_payment
      end
      collection do
        get :inventory 
      end
    end
    resources :accounts
    resources :royalties, only: [:index, :show]
    get 'inventory', to: 'inventory#index'
    # Futuramente: resources :franchises (para cadastrar novas lojas)
    # Futuramente: resources :dashboard (para ver vendas gerais)
  end

  # --- ÁREA DO FRANQUEADO (SaaS) ---
  get 'dashboard', to: 'dashboard#index', as: :tenant_root

  get 'audit_logs', to: 'audit_logs#index'

  resources :users, only: [:index, :new, :create, :destroy]

  # --- Módulo: Operacional (Vendas) ---
  resources :orders, only: [:index, :new, :create, :show] do
    # Se precisar de ações extras, como 'cancelar', adicione aqui:
    member do
      patch :cancel
    end
  end

  # Clientes (Cadastrados na hora do pedido)
  resources :customers

  # --- Módulo: Cozinha (KDS) ---
  # Usamos apenas index (ver lista) e update (avançar status)
  resources :kitchen, only: [:index, :update]

  resources :supply_orders, only: [:index, :new, :create, :show] do
    member do
      patch :upload_receipt
      patch :receive 
      patch :pay
    end
  end

  # --- Módulo: Backoffice (Cadastros) ---
  resources :products
  resources :categories
  resources :sizes
  
  # Estoque e Ficha Técnica
  resources :ingredients do
    member do
      get :movements 
    end
  end
  resources :recipes

  get 'reports', to: 'reports#index', as: :reports
  get 'profitability_report', to: 'reports#profitability'




  # Se no futuro você criar o painel da "Matriz" (Headquarters), seria aqui:
  # namespace :headquarters do
  #   resources :accounts
  #   resources :reports
  # end
end