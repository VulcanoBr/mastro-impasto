class Order < ApplicationRecord

  has_paper_trail # Monitora mudanças de status e deleções
  
  belongs_to :account
  belongs_to :customer
  has_many :order_items, dependent: :destroy
  
  accepts_nested_attributes_for :order_items, allow_destroy: true, reject_if: :all_blank

  enum :status, { draft: 0, kitchen: 1, delivery: 2, completed: 3, canceled: 4 }, default: :kitchen

  before_save :ensure_total_is_calculated
  
  default_scope { where(account_id: Current.account&.id) }

  def calculate_total!
    # Soma os preços dos itens (garantindo que nulos sejam 0)
    total = order_items.sum { |item| item.price_cents.to_i }
    update_column(:total_cents, total) 
    total
  end

  private

  def ensure_total_is_calculated
    # Se o total for 0 ou nulo, tenta calcular antes de salvar
    if total_cents.blank? || total_cents == 0
      self.total_cents = order_items.sum { |item| item.price_cents.to_i }
    end
  end

end