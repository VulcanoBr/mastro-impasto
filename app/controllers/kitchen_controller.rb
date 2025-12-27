class KitchenController < ApplicationController
  def index
    # Mostra apenas o que está "Na Cozinha"
    # @orders = Order.where(status: :kitchen).order(:created_at)
    @orders = Order.kitchen
                   .includes(order_items: [:size, :products])
                   .order(created_at: :asc)
  end

  # Ação para o cozinheiro marcar como "Pronto"
  def update
    @order = Order.find(params[:id])
    
    if @order.delivery! # Status mudou de kitchen para delivery
      # DISPARA A BAIXA DE ESTOQUE
      Inventory::DecrementStockService.new(@order).call
      
      redirect_to kitchen_index_path, notice: "Pedido ##{@order.id} pronto e estoque baixado!"
    else
      redirect_to kitchen_index_path, alert: "Erro ao atualizar status."
    end
  end
  
end