class ReceiveSupplyOrderService
  def initialize(supply_order)
    @supply_order = supply_order
    @account = supply_order.account
  end

  def call
    return false if @supply_order.delivered? || @supply_order.canceled?
    return false unless @supply_order.shipped? || @supply_order.approved?

    ActiveRecord::Base.transaction do
      @supply_order.supply_order_items.each do |order_item|
        process_item(order_item)
      end
      @supply_order.update!(status: :delivered)
    end
    true
  rescue StandardError => e
    puts "Erro ao receber estoque: #{e.message}"
    false
  end

  private

  def process_item(order_item)
    supply_item = order_item.supply_item
    return unless supply_item.target_ingredient_name.present?

    ingredient = @account.ingredients.find_or_initialize_by(
      name: supply_item.target_ingredient_name
    )

    if ingredient.new_record?
      ingredient.unit = supply_item.target_unit
      ingredient.stock_quantity = 0
    end

    # Captura o saldo ANTES da soma para o histórico
    previous = ingredient.stock_quantity
    
    # Calcula quanto adicionar
    amount_to_add = order_item.quantity * supply_item.target_quantity

    # Atualiza o preço de custo no ingrediente baseado no valor da compra
    # Proteção contra divisão por zero
    if supply_item.target_quantity.to_f > 0
      price_per_unit_cents = (order_item.price_cents / supply_item.target_quantity).to_i
      ingredient.cost_price_cents = price_per_unit_cents
    end

    ingredient.stock_quantity += amount_to_add

    if ingredient.save
      # REGISTRA NO HISTÓRICO (Usando variáveis corrigidas)
      StockMovement.create!(
        ingredient: ingredient,
        account: @account,
        quantity: amount_to_add,
        previous_quantity: previous,
        new_quantity: ingredient.stock_quantity,
        movement_type: :input,
        origin: @supply_order,
        notes: "Recebimento de Suprimento ##{@supply_order.id}"
      )
    end
  end
end