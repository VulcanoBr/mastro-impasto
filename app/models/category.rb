class Category < ApplicationRecord
  belongs_to :account
  has_many :products, dependent: :destroy

  # Garante que as buscas sempre filtrem pela loja logada
  default_scope { where(account_id: Current.account&.id) }

  validates :name, presence: true, uniqueness: { scope: :account_id, message: "já existe uma categoria com este nome nesta unidade" }
end