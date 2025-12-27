class SupplyItem < ApplicationRecord
  has_many :supply_order_items
  
  validates :name, presence: true
  validates :price_cents, presence: true
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }

  def has_stock?(requested_quantity)
    stock_quantity >= requested_quantity
  end
  
  # --- Atributo Virtual para o Formulário ---
  def price
    return 0 unless price_cents
    price_cents / 100.0
  end

  def price=(value)
    self.price_cents = (value.to_f * 100).to_i
  end
end