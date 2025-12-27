module Headquarters
  class SupplyOrdersController < ApplicationController
    # Pula a verificação de tenant pois a matriz acessa dados globais
    skip_before_action :set_tenant
    
    # Define o pedido para as ações específicas
    before_action :set_supply_order, only: [:show, :approve, :generate_payment, :ship, :cancel]

    def index
      @supply_orders = SupplyOrder.unscoped.includes(:account).order(created_at: :desc)

      if params[:status].present? && SupplyOrder.statuses.keys.include?(params[:status])
        @supply_orders = @supply_orders.where(status: params[:status])
      end
    end

    def show; end

    # Ação 1: Aprova o pedido
    def approve
      if can_fulfill_order?(@supply_order)
        @supply_order.approved! # Status: Aprovado
        redirect_to headquarters_supply_order_path(@supply_order), notice: "Pedido aprovado! Próximo passo: Gerar cobrança."
      else
        redirect_to headquarters_supply_order_path(@supply_order), alert: "Sem estoque na Matriz!"
      end
    end


    # Ação 2: Gera o financeiro e envia e-mail
    def generate_payment
      Payment.transaction do
        @payment = Payment.create!(
          supply_order: @supply_order,
          amount_cents: @supply_order.total_cents,
          due_date: 7.days.from_now,
          status: :pending,
          barcode: "23793.38128 60033.488511 43000.063304 9 950100000#{rand(1000..9999)}",
          pix_code: "00020126580014BR.GOV.BCB.PIX0136#{SecureRandom.uuid}"
        )
        @supply_order.awaiting_payment! 
        SupplyOrderMailer.payment_issued(@supply_order).deliver_later
      end
      redirect_to headquarters_supply_order_path(@supply_order), notice: "Cobrança gerada e enviada ao franqueado!"
    end

    def confirm_payment
      @supply_order = SupplyOrder.unscoped.find(params[:id])
      
      Payment.transaction do
        # 1. Marca o pagamento como pago
        @supply_order.payment&.update!(status: :paid, paid_at: Time.current)
        
        # 2. MUDA O STATUS DO PEDIDO PARA PAID (AQUI A MUDANÇA)
        @supply_order.paid! 
      end

      redirect_to headquarters_supply_order_path(@supply_order), notice: "Pagamento confirmado! O pedido está pronto para envio."
    end

    # Ação 3: Envia os produtos (Baixa o estoque da Matriz)
    def ship
      # Certifique-se que o arquivo app/services/headquarters/ship_supply_order_service.rb existe!
      service = Headquarters::ShipSupplyOrderService.new(@supply_order)
      
      if service.call
        redirect_to headquarters_supply_order_path(@supply_order), notice: "Pedido enviado e estoque da Matriz atualizado!"
      else
        redirect_to headquarters_supply_order_path(@supply_order), alert: "Erro ao enviar: Verifique o estoque da Matriz."
      end
    end

    # Ação 4: Cancela o pedido
    def cancel
      @supply_order.canceled!
      redirect_to headquarters_supply_order_path(@supply_order), notice: "Pedido cancelado."
    end

    private

    def set_supply_order
      @supply_order = SupplyOrder.unscoped.find(params[:id])
    end

    def can_fulfill_order?(order)
      order.supply_order_items.all? do |item|
        item.supply_item.stock_quantity >= item.quantity
      end
    end
  end
end