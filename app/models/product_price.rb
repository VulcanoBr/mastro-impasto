class ProductPrice < ApplicationRecord

  has_paper_trail # Monitora mudanças de preço
  belongs_to :product
  belongs_to :size

  validates :price_cents, presence: true, numericality: { greater_than: 0 }

  def price
    price_cents.to_f / 100 if price_cents
  end

  def price=(value)
    self.price_cents = (value.to_f * 100).to_i if value.present?
  end
end