class Product < ApplicationRecord
  belongs_to :account
  belongs_to :category
  has_many :product_prices, dependent: :destroy
  has_many :sizes, through: :product_prices
  has_many :recipes, as: :recipeable, dependent: :destroy
  accepts_nested_attributes_for :recipes, allow_destroy: true, reject_if: :all_blank

  # Permite salvar preços junto com o produto
  accepts_nested_attributes_for :product_prices, allow_destroy: true, reject_if: :all_blank

  default_scope { where(account_id: Current.account&.id) }

  validates :name, presence: true

  # Atributo virtual para facilitar o formulário (Decimal para Centavos)
  def base_price
    base_price_cents.to_f / 100 if base_price_cents
  end

  def base_price=(value)
    self.base_price_cents = (value.to_f * 100).to_i if value.present?
  end

  def topping_cost_cents
    recipes.sum { |r| r.total_cost_cents }
  end
  
end