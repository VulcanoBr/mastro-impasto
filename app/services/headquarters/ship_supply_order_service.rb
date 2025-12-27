module Headquarters
  class ShipSupplyOrderService
    def initialize(supply_order)
      @supply_order = supply_order
    end

    def call
      return false unless can_ship?

      ActiveRecord::Base.transaction do
        @supply_order.supply_order_items.each do |item|
          supply_item = item.supply_item
          # Subtrai do estoque global da Matriz
          supply_item.update!(stock_quantity: supply_item.stock_quantity - item.quantity)
        end
        @supply_order.shipped!
      end
      true
    rescue => e
      Rails.logger.error "Erro no envio: #{e.message}"
      false
    end

    private

    def can_ship?
      @supply_order.paid? && 
      @supply_order.supply_order_items.all? { |i| i.supply_item.stock_quantity >= i.quantity }
    end
  end
end