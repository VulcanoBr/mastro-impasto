class Payment < ApplicationRecord
  belongs_to :supply_order

  has_one_attached :receipt_file
  
  enum :status, { pending: 0, processing: 1, paid: 2, expired: 3, failed: 4 }, default: :pending

  validates :amount_cents, :due_date, presence: true

  def amount
    amount_cents / 100.0
  end
end