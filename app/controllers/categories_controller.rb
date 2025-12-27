# app/controllers/categories_controller.rb
class CategoriesController < ApplicationController
  before_action :set_category, only: %i[ edit update destroy ]
  before_action :authorize_manager!, except: [:index]

  def index
    @categories = Category.order(:name)
  end

  def new
    @category = Category.new
  end

  def edit
  end

  def create
    @category = Category.new(category_params)
    @category.account = Current.account

    if @category.save
      redirect_to categories_path, notice: "Categoria criada com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @category.update(category_params)
      redirect_to categories_path, notice: "Categoria atualizada."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.products.any?
      redirect_to categories_path, alert: "Não é possível excluir uma categoria que possui produtos cadastrados."
    else
      @category.destroy
      redirect_to categories_path, notice: "Categoria removida."
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name)
  end

  def authorize_manager!
    unless current_user.manager? || current_user.franchise_admin?
      redirect_to categories_path, alert: "Acesso negado. Apenas gerentes podem alterar o cardápio."
    end
  end
end