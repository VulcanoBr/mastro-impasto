module Inventory
  class DecrementStockService
    def initialize(order)
      @order = order
    end

    def call
      ActiveRecord::Base.transaction do
        @order.order_items.each do |item|
          # Verificação segura: Se o item tiver um bundle (combo) associado
          if item.respond_to?(:bundle) && item.bundle.present?
            # É UM COMBO: Baixa cada seleção individualmente
            item.order_item_selections.each do |selection|
              decrement_recipes_for(selection.product, item.quantity)
            end
          else
            # 1. Baixa Ingredientes do TAMANHO (Massa, Caixa)
            if item.size.present?
              decrement_recipes_for(item.size, item.quantity)
            end

            # 2. Baixa Ingredientes dos SABORES (Recheios)
            flavors_count = item.products.count
            if flavors_count > 0
              item.products.each do |product|
                # Proporção para meio-a-meio
                multiplier = item.quantity.to_f / flavors_count
                decrement_recipes_for(product, multiplier)
              end
            end
          end
        end
      end
    end

    private

    def decrement_recipes_for(recipeable, multiplier)
      recipeable.recipes.each do |recipe|
        ingredient = recipe.ingredient
        previous = ingredient.stock_quantity
        amount_to_subtract = recipe.quantity * multiplier
        
        # Subtrai o valor (método subtract! que criamos no model Ingredient)
        ingredient.subtract!(amount_to_subtract)

        # Envia e-mail se atingir o mínimo
        if ingredient.respond_to?(:low_stock?) && ingredient.low_stock?
          StockMailer.low_stock_alert(ingredient).deliver_later
        end
        
        # REGISTRA NO HISTÓRICO DE SAÍDA
        StockMovement.create!(
          ingredient: ingredient,
          account: ingredient.account,
          quantity: -amount_to_subtract,
          previous_quantity: previous,
          new_quantity: ingredient.stock_quantity,
          movement_type: :output,
          origin: @order,
          notes: "Venda Pedido ##{@order.id}"
        )
      end
    end
  end
end