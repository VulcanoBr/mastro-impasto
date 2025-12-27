class DashboardController < ApplicationController
  def index
    # Define o range de tempo: Hoje (início do dia até agora)
    today = Time.zone.now.beginning_of_day..Time.zone.now.end_of_day

    # 1. KPIs (Indicadores Chave)
    @orders_today = Order.where(created_at: today).where.not(status: :canceled)
    @total_revenue = @orders_today.sum(:total_cents) # Valor em centavos
    @orders_count = @orders_today.count
    
    # Pedidos que estão travados na cozinha agora
    @kitchen_queue = Order.where(status: :kitchen).count

    # 2. Listas para as Tabelas
    # Últimos 10 pedidos (independente do status)
    @recent_orders = Order.includes(:customer)
                          .order(created_at: :desc)
                          .limit(10)

    # 3. Alerta de Estoque Baixo (Ingredientes com menos de 10 unidades/kg)
    @low_stock_ingredients = Ingredient.where("stock_quantity < 10").limit(5)
  end
end