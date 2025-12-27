# app/controllers/headquarters/inventory_controller.rb
module Headquarters
  class InventoryController < ApplicationController
    skip_before_action :set_tenant

    def index
      # 1. Busca todos os ingredientes de todas as contas que estão abaixo do mínimo
      # Usamos .unscoped para ignorar o isolamento de tenant
      @low_stock_alerts = Ingredient.unscoped
                                    .includes(:account)
                                    .where("stock_quantity <= minimum_quantity")
                                    .order("accounts.name ASC")

      # 2. Resumo por Item (Para a Matriz saber o que produzir/comprar em larga escala)
      # Ex: "Quantas lojas no total estão sem Farinha?"
      @network_demand = Ingredient.unscoped
                                  .where("stock_quantity <= minimum_quantity")
                                  .group(:name)
                                  .count

      # 3. Estatísticas Rápidas
      @total_stores_at_risk = @low_stock_alerts.pluck(:account_id).uniq.count
      @supply_items = SupplyItem.order(name: :asc)
    end
  end
end