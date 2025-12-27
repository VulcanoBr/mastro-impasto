# app/models/customer.rb
class Customer < ApplicationRecord
  belongs_to :account
  has_many :orders, dependent: :destroy

  default_scope { where(account_id: Current.account&.id) }

  validates :name, :phone, presence: true
  # Garante que o telefone seja único dentro da mesma franquia
  validates :phone, uniqueness: { scope: :account_id, message: "já cadastrado nesta unidade" }

  # Helper para formatar o endereço na listagem
  def full_address
    [address, zip_code].compact.join(" - ")
  end
end