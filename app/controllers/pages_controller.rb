# app/controllers/pages_controller.rb
class PagesController < ApplicationController
  # Pula a autenticação e a definição de tenant para a Home pública
  skip_before_action :authenticate_user!, only: [:home, :demonstration]
  skip_before_action :set_tenant, only: [:home]

  def home
    # Se o usuário já estiver logado e tentar acessar a home, 
    # ele é redirecionado para o seu respectivo dashboard
    if user_signed_in?
      redirect_to current_user.franchise_admin? ? headquarters_root_path : tenant_root_path
    end
  end

  def demonstration
    # Podemos carregar alguns números reais do banco para dar "vida" à demo
    # (Opcional: usar dados estáticos para garantir que a página sempre esteja bonita)
    @total_stores = Account.count
    @total_products = SupplyItem.count
  end

end