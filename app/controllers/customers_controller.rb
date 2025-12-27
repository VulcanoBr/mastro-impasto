# app/controllers/customers_controller.rb
class CustomersController < ApplicationController
  before_action :set_customer, only: %i[ show edit update destroy ]

  def index
    @customers = Customer.order(name: :asc)
    
    # Filtro de busca simples
    if params[:query].present?
      q = "%#{params[:query]}%"
      @customers = @customers.where("name ILIKE ? OR phone ILIKE ?", q, q)
    end
    
    @customers = @customers.page(params[:page]).per(10) if defined?(Kaminari)
  end

  def show
    # Carrega o histórico de pedidos para a view show
    @recent_orders = @customer.orders.order(created_at: :desc).limit(5)
  end

  def new
    @customer = Customer.new
  end

  def edit; end

  def create
    @customer = Customer.new(customer_params)
    @customer.account = Current.account

    if @customer.save
      redirect_to customer_path(@customer), notice: "Cliente cadastrado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @customer.update(customer_params)
      redirect_to customer_path(@customer), notice: "Cadastro atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @customer.destroy
    redirect_to customers_path, notice: "Cliente removido do sistema."
  end

  private

  def set_customer
    @customer = Customer.find(params[:id])
  end

  def customer_params
    params.require(:customer).permit(:name, :phone, :address, :zip_code)
  end
end