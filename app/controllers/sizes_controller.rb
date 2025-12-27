# app/controllers/sizes_controller.rb
class SizesController < ApplicationController
  before_action :set_size, only: %i[ show edit update destroy ]
  before_action :authorize_manager!

  def index
    @sizes = Size.order(:slices)
  end

  def show; end

  def new
    @size = Size.new(multiplier: 1.0)
  end

  def edit; end

  def create
    @size = Size.new(size_params)
    @size.account = Current.account

    if @size.save
      redirect_to sizes_path, notice: "Tamanho cadastrado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @size.update(size_params)
      redirect_to sizes_path, notice: "Tamanho atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @size.product_prices.any?
      redirect_to sizes_path, alert: "Não é possível excluir este tamanho pois existem preços vinculados a ele no cardápio."
    else
      @size.destroy
      redirect_to sizes_path, notice: "Tamanho removido."
    end
  end

  private

  def set_size
    @size = Size.find(params[:id])
  end

  def size_params
    params.require(:size).permit(:name, :slices, :multiplier)
  end

  def authorize_manager!
    unless current_user.manager? || current_user.franchise_admin?
      redirect_to tenant_root_path, alert: "Acesso negado."
    end
  end
end