class SupplyOrder < ApplicationRecord
  belongs_to :account
  has_many :supply_order_items, dependent: :destroy
  has_one :payment, dependent: :destroy
  
  # Aceita criar itens direto no formulário do pedido
  accepts_nested_attributes_for :supply_order_items, allow_destroy: true, reject_if: :all_blank

  # Escopo para garantir que o franqueado só veja seus pedidos
  default_scope { where(account_id: Current.account&.id) }

  enum :status, { 
    pending: 0, 
    approved: 1, 
    awaiting_payment: 2, 
    paid: 3, 
    shipped: 4, 
    delivered: 5, 
    canceled: 6 
  }

  validate :must_have_at_least_one_item

  def calculate_total!
    # Soma (Quantidade * Preço Unitário do Item)
    total = supply_order_items.sum { |item| item.quantity * item.price_cents }
    update(total_cents: total)
  end

  private

  def must_have_at_least_one_item
    if supply_order_items.reject(&:marked_for_destruction?).none? { |i| i.quantity.to_i > 0 }
      errors.add(:base, "O pedido deve conter pelo menos um item com quantidade válida.")
    end
  end
  
end