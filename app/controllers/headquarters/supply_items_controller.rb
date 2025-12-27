module Headquarters
  class SupplyItemsController < ApplicationController
    # Importante: Em um app real, aqui você teria um:
    # before_action :authenticate_admin_user!
    # Para garantir que apenas o dono da rede acesse, e não um gerente de loja.

    # Removemos o set_tenant pois a Matriz não é uma 'loja' (Account) específica
    skip_before_action :set_tenant
    before_action :set_supply_order, only: [:show, :approve, :cancel, :ship]

    def index
      @supply_items = SupplyItem.order(name: :asc)
      @supply_orders = SupplyOrder.unscoped.includes(:account).order(created_at: :desc)
    end

    def inventory
      @supply_items = SupplyItem.all.order(:stock_quantity)
    end

    def show; end

    def new
      @supply_item = SupplyItem.new
    end

    def create
      @supply_item = SupplyItem.new(supply_item_params)

      if @supply_item.save
        redirect_to headquarters_supply_items_path, notice: "Produto de revenda cadastrado com sucesso."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @supply_item = SupplyItem.find(params[:id])
    end

    def update
      @supply_item = SupplyItem.find(params[:id])

      if @supply_item.update(supply_item_params)
        redirect_to headquarters_supply_items_path, notice: "Produto atualizado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @supply_item = SupplyItem.find(params[:id])
      @supply_item.destroy
      redirect_to headquarters_supply_items_path, notice: "Produto removido do catálogo."
    end

    def approve
      # Verifica estoque antes de aprovar
      if can_fulfill_order?(@supply_order)
        @supply_order.approved!
        redirect_to headquarters_supply_order_path(@supply_order), notice: "Pedido aprovado com sucesso!"
      else
        redirect_to headquarters_supply_order_path(@supply_order), alert: "Estoque insuficiente na Matriz para aprovar este pedido!"
      end
    end

    def ship
      # Serviço que baixa estoque da Matriz e envia
      service = Headquarters::ShipSupplyOrderService.new(@supply_order)
      if service.call
        redirect_to headquarters_supply_order_path(@supply_order), notice: "Pedido enviado e estoque da Matriz atualizado!"
      else
        redirect_to headquarters_supply_order_path(@supply_order), alert: "Erro ao enviar: Estoque insuficiente."
      end
    end

    def cancel
      @supply_order.canceled!
      redirect_to headquarters_supply_order_path(@supply_order), notice: "Pedido cancelado."
    end

    private

    def set_supply_order
      @supply_order = SupplyOrder.unscoped.find(params[:id])
    end

    def supply_item_params
      params.require(:supply_item).permit(
        :name, :description, :unit, :price_cents, :active,
        :target_ingredient_name, :target_quantity, :target_unit, :stock_quantity
      )
    end

    def can_fulfill_order?(order)
      order.supply_order_items.all? do |item|
        item.supply_item.stock_quantity >= item.quantity
      end
    end
    
  end
end