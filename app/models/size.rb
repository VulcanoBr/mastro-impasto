class Size < ApplicationRecord
  belongs_to :account
  has_many :product_prices, dependent: :destroy
  has_many :order_items
  has_many :recipes, as: :recipeable, dependent: :destroy
  accepts_nested_attributes_for :recipes, allow_destroy: true, reject_if: :all_blank

  default_scope { where(account_id: Current.account&.id) }

  validates :name, presence: true, uniqueness: { scope: :account_id }
  validates :slices, presence: true, numericality: { greater_than: 0 }
  validates :multiplier, presence: true, numericality: { greater_than: 0 }

  def cost_cents
    recipes.sum { |r| r.total_cost_cents }
  end
  
end