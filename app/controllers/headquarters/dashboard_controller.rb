module Headquarters
  class DashboardController < ApplicationController
    skip_before_action :set_tenant # Não estamos em nenhuma loja específica

    def index
      # 1. Escopo Global: Pedidos de TODAS as lojas (ignorando o filtro de tenant)
      # Filtramos apenas pedidos válidos (não cancelados)
      global_orders = Order.unscoped.where.not(status: :canceled)

      # 2. KPIs Gerais (Indicadores)
      @total_revenue_cents = global_orders.sum(:total_cents)
      @total_orders_count = global_orders.count
      
      # Cálculo Estimado de Royalties (Receita da Matriz)
      # Lógica simplificada: Vamos pegar a média de royalties (ex: 5%) sobre o faturamento total
      # Num sistema real, cada loja tem sua % e o cálculo seria loja a loja.
      avg_royalty = Account.average(:royalty_rate) || 5.0
      @projected_royalties = @total_revenue_cents * (avg_royalty / 100.0)

      # 3. Ranking de Melhores Franquias (Top 5)
      # Agrupa pedidos por account_id e soma o total_cents
      # Retorna um Hash: { 1 => 50000, 2 => 12000 } (AccountID => Faturamento)
      ranking_hash = global_orders.group(:account_id)
                                  .sum(:total_cents)
                                  .sort_by { |_k, v| -v } # Ordena decrescente
                                  .first(5)

      # Carrega os objetos Account para exibir o nome (evita N+1 queries parciais)
      accounts_ids = ranking_hash.map(&:first)
      @top_accounts = Account.find(accounts_ids).index_by(&:id)
      @ranking_data = ranking_hash # Passamos o hash para a view iterar

      # 4. Últimos Pedidos da Rede (Feed em Tempo Real)
      @latest_global_orders = Order.unscoped
                                   .includes(:account, :customer)
                                   .where.not(status: :canceled)
                                   .order(created_at: :desc)
                                   .limit(10)
    end
  end
end