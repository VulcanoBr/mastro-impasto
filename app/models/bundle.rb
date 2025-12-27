# app/models/bundle.rb
class Bundle < ApplicationRecord
  belongs_to :account
  has_many :bundle_items, dependent: :destroy
  has_many :order_items
  
  accepts_nested_attributes_for :bundle_items, allow_destroy: true
  
  default_scope { where(account_id: Current.account&.id) }
  
  def price
    price_cents / 100.0
  end

  def price=(value)
    self.price_cents = (value.to_f * 100).to_i
  end
end

