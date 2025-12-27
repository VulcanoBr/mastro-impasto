# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  before_action :set_product, only: %i[ show edit update destroy ]
  before_action :authorize_manager!, except: [:index, :show]

  def index
    @products = Product.includes(:category).order("categories.name ASC, products.name ASC")
  end

  def show
    @product_prices = @product.product_prices.includes(:size)
  end

  def new
    @product = Product.new
    # Opcional: já inicia os campos de preços para todos os tamanhos cadastrados
    Size.all.each do |size|
      @product.product_prices.build(size: size)
    end
  end

  def edit
    # Se surgiram tamanhos novos que não têm preço cadastrado neste produto:
    existing_size_ids = @product.product_prices.pluck(:size_id)
    Size.where.not(id: existing_size_ids).each do |size|
      @product.product_prices.build(size: size)
    end
  end

  def create
    @product = Product.new(product_params)
    @product.account = Current.account

    if @product.save
      redirect_to product_path(@product), notice: "Produto criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @product.update(product_params)
      redirect_to product_path(@product), notice: "Produto atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to products_path, notice: "Produto removido."
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :name, :description, :category_id, :active, :base_price,
      product_prices_attributes: [:id, :size_id, :price, :_destroy]
    )
  end

  def authorize_manager!
    unless current_user.manager? || current_user.franchise_admin?
      redirect_to products_path, alert: "Acesso negado."
    end
  end
end