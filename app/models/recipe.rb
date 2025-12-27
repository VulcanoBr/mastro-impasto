class Recipe < ApplicationRecord
  belongs_to :ingredient
  # Polymorphic: Pode pertencer a um Product (recheio) ou a um Size (massa)
  belongs_to :recipeable, polymorphic: true

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :ingredient_id, presence: true

  def total_cost_cents
    # Calcula: Quantidade (ex: 0.200kg) * Custo do Ingrediente (ex: 4000 centavos)
    (quantity * (ingredient.cost_price_cents || 0)).to_i
  end
  
end