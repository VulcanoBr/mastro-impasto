# app/models/stock_movement.rb
class StockMovement < ApplicationRecord
  belongs_to :ingredient
  belongs_to :account
  belongs_to :origin, polymorphic: true, optional: true

  default_scope { where(account_id: Current.account&.id) }

  # Enum para identificar o tipo de movimento
  enum :movement_type, { 
    input: 0,      # Entrada (Compra da Matriz)
    output: 1,     # Saída (Venda/Pedido)
    adjustment: 2, # Ajuste Manual (Perda/Erro)
    return: 3      # Devolução
  }

  validates :quantity, :previous_quantity, :new_quantity, :movement_type, presence: true
end