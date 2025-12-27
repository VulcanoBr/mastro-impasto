class Ingredient < ApplicationRecord
  belongs_to :account
  has_many :recipes, dependent: :destroy
  has_many :stock_movements, dependent: :destroy

  enum :category, { raw_material: 0, finished_good: 1, packaging: 2 } # Insumo, Produto Pronto, Embalagem

  default_scope { where(account_id: Current.account&.id) }

  validates :name, :unit, presence: true
  validates :stock_quantity, numericality: true
  validates :minimum_quantity, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

   scope :low_stock, -> { where("stock_quantity <= minimum_quantity") }

  # Método para baixar o estoque
  def subtract!(amount)
    update!(stock_quantity: stock_quantity - amount)
  end

  def low_stock?
    return false if minimum_quantity.nil?
    stock_quantity <= minimum_quantity
  end

  def cost_price
    cost_price_cents.to_f / 100 if cost_price_cents
  end

  def cost_price=(value)
    self.cost_price_cents = (value.to_f * 100).to_i if value.present?
  end

end