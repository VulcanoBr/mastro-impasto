# app/controllers/reports_controller.rb
class ReportsController < ApplicationController
  def index
    # Definir período (Padrão: últimos 30 dias)
    @start_date = params[:start_date].present? ? params[:start_date].to_date.beginning_of_day : 30.days.ago.beginning_of_day
    @end_date = params[:end_date].present? ? params[:end_date].to_date.end_of_day : Time.current.end_of_day
    
    @range = @start_date..@end_date

    # 1. KPIs Financeiros (Apenas pedidos finalizados)
    @orders = Order.where(created_at: @range).completed
    @total_revenue = @orders.sum(:total_cents) / 100.0
    @orders_count = @orders.count
    @avg_ticket = @orders_count > 0 ? (@total_revenue / @orders_count) : 0

    # 2. Vendas Diárias (Para o Gráfico de Linha)
    @sales_by_day = @orders.group_by_day(:created_at).sum("total_cents / 100.0")

    # 3. Produtos Mais Vendidos (Top 10 Sabores/Itens)
    # Buscamos através dos OrderItemFlavors para contar metades de pizza corretamente
    @top_products = OrderItemFlavor.joins(order_item: :order)
                               .where(orders: { created_at: @range, status: :completed })
                               .group(:product_id)
                               .select("product_id, count(product_id) as total_qty")
                               .order("total_qty DESC")
                               .limit(10)
                               .includes(:product)

    @top_combos = OrderItem.where.not(bundle_id: nil)
                       .group(:bundle_id)
                       .select("bundle_id, count(bundle_id) as total")
                       .order("total DESC")
                       .includes(:bundle)
  
  end

  def profitability
    # Buscamos todos os preços cadastrados (Produto x Tamanho)
    # Incluímos as associações para evitar N+1
    @prices = ProductPrice.includes(:size, product: { recipes: :ingredient })
                          .joins(:product)
                          .order("products.name ASC")

    @profit_data = @prices.map do |pp|
      product = pp.product
      size = pp.size

      # Custo Total = Custo da Massa (Tamanho) + Custo do Recheio (Produto)
      total_cost_cents = size.cost_cents + product.topping_cost_cents
      sale_price_cents = pp.price_cents
      profit_cents = sale_price_cents - total_cost_cents
      
      # Margem em %
      margin_percent = sale_price_cents > 0 ? (profit_cents.to_f / sale_price_cents * 100).round(2) : 0

      {
        product_name: product.name,
        size_name: size.name,
        sale_price: sale_price_cents / 100.0,
        cost: total_cost_cents / 100.0,
        profit: profit_cents / 100.0,
        margin: margin_percent
      }
    end
  end

end