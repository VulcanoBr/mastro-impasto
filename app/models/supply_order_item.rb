class SupplyOrderItem < ApplicationRecord
  belongs_to :supply_order
  belongs_to :supply_item

  # Callback para congelar o preço no momento da compra
  before_create :set_price

  private

  def set_price
    self.price_cents = supply_item.price_cents
  end
end