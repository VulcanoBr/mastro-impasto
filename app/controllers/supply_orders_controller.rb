class SupplyOrdersController < ApplicationController
  def index
    @supply_orders = SupplyOrder.order(created_at: :desc)
  end

  def new
    @supply_order = SupplyOrder.new
    # Carrega todos os itens disponíveis da Matriz para exibir no formulário
    @available_items = SupplyItem.where(active: true)
    
    # Prepara um item vazio para cada produto disponível (Truque para facilitar a view)
    @available_items.each do |item|
      @supply_order.supply_order_items.build(supply_item: item)
    end
  end

  def create
    @supply_order = SupplyOrder.new(supply_order_params)
    @supply_order.account = Current.account
    @supply_order.status = :pending

    # Filtra itens com quantidade zero (para não salvar lixo)
    @supply_order.supply_order_items = @supply_order.supply_order_items.select { |i| i.quantity > 0 }

    if @supply_order.supply_order_items.any? && @supply_order.save
      @supply_order.calculate_total!
      redirect_to supply_order_path(@supply_order), notice: "Pedido enviado com sucesso!"
    else
      @available_items = SupplyItem.where(active: true)
      flash.now[:alert] = "Selecione pelo menos um item com quantidade maior que zero."
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @supply_order = SupplyOrder.find(params[:id])
  end

  def receive
    @supply_order = SupplyOrder.find(params[:id])
    # Executa o serviço
    service = ReceiveSupplyOrderService.new(@supply_order)

    if service.call
      redirect_to @supply_order, notice: "Estoque atualizado com sucesso! Itens adicionados."
    else
      redirect_to @supply_order, alert: "Erro ao receber pedido. Verifique o status."
    end
  end

  def pay
    @supply_order = SupplyOrder.find(params[:id])
    @payment = @supply_order.payment

    if @payment.update(status: :paid, paid_at: Time.current)
      # Opcional: Notificar a Matriz via e-mail que o franqueado pagou
      redirect_to supply_order_path(@supply_order), notice: "Pagamento simulado com sucesso! Aguarde o envio pela Matriz."
    else
      redirect_to supply_order_path(@supply_order), alert: "Erro ao processar pagamento."
    end
  end

  def upload_receipt
    @supply_order = SupplyOrder.find(params[:id])
    @payment = @supply_order.payment

    if @payment.update(receipt_params.merge(status: :processing))
      redirect_to supply_order_path(@supply_order), notice: "Comprovante enviado com sucesso! A Matriz irá validar o pagamento."
    else
      redirect_to supply_order_path(@supply_order), alert: "Erro ao enviar arquivo."
    end
  end

  private

  def receipt_params
    params.require(:payment).permit(:receipt_file)
  end

  def supply_order_params
    params.require(:supply_order).permit(
      :notes,
      supply_order_items_attributes: [:supply_item_id, :quantity]
    )
  end
end