class OrdersController < ApplicationController

  before_action :set_order, only: %i[ show edit cancel ]

  def index
    # Lista pedidos do dia, exceto os cancelados
    @orders = Order.includes(:customer).where(created_at: Time.zone.now.beginning_of_day..Time.zone.now.end_of_day)
                   .where.not(status: :canceled)
                   .order(created_at: :desc)
  end

  def show
    @order_items = @order.order_items.includes(:size, :products)
  end

  def edit; end

  def new
    @order = Order.new
    @order.order_items.build
    # Carrega dados para o formulário do PDV
    @categories = Category.includes(:products).all
    @sizes = Size.all
  end

  def create
    @order = Order.new(order_params)
    @order.account = Current.account
    @order.status = :kitchen # Vai direto para a cozinha

    if @order.save
      # Aqui entra a lógica de calcular o total (Service Object sugerido anteriormente)
      @order.calculate_total! 
      
      # Opcional: Disparar Job para atualizar tela da cozinha via WebSocket
      # KitchenUpdateJob.perform_later(@order.id)
      
      redirect_to new_order_path, notice: "Pedido ##{@order.id} enviado para a cozinha!"
    else
      @categories = Category.includes(:products).all
      render :new, status: :unprocessable_entity
    end
  end

  def cancel
    @order.canceled!
    redirect_to orders_path, notice: "Pedido cancelado."
  end


  private

  def set_order
    @order = Order.find(params[:id])
  end

  def order_params
    # Aceita atributos aninhados (Nested Attributes) para criar itens junto com o pedido
    params.require(:order).permit(
      :customer_id, :payment_method, :notes, :status,
      order_items_attributes: [
        :id, :size_id, :quantity, :observation, :price_cents, :_destroy,
        order_item_flavors_attributes: [:id, :product_id, :_destroy]
      ]
    )
  end
end
