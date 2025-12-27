class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :size, optional: true # Opcional pois Bebida não tem size
  has_many :order_item_flavors, dependent: :destroy
  has_many :products, through: :order_item_flavors
  belongs_to :bundle, optional: true
  has_many :order_item_selections, dependent: :destroy
  has_many :selected_products, through: :order_item_selections, source: :product

  accepts_nested_attributes_for :order_item_flavors, allow_destroy: true
  accepts_nested_attributes_for :order_item_selections, allow_destroy: true

  # Validação customizada: Pizza precisa de sabores
  validate :must_have_flavors_if_pizza

  private

  def must_have_flavors_if_pizza
    if size.present? && order_item_flavors.empty?
      errors.add(:base, "Uma pizza precisa ter pelo menos 1 sabor")
    end
  end
end