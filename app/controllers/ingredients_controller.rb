# app/controllers/ingredients_controller.rb
class IngredientsController < ApplicationController

  before_action :set_ingredient, only: %i[ edit update ]
  before_action :authorize_manager!

  def index
    @ingredients = Ingredient.order(:name)
    @low_stock_items = Ingredient.low_stock 
  end

  def new
    @ingredient = Ingredient.new
  end

  def create
    @ingredient = Ingredient.new(ingredient_params)
    @ingredient.account = Current.account
    if @ingredient.save
      redirect_to ingredients_path, notice: "Ingrediente cadastrado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @ingredient.update(ingredient_params)
      redirect_to ingredients_path, notice: "Estoque atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def movements
    @ingredient = Ingredient.find(params[:id])
    @movements = @ingredient.stock_movements.order(created_at: :desc).limit(20)
  end

  private

  def set_ingredient
    @ingredient = Ingredient.find(params[:id])
  end

  def ingredient_params
    params.require(:ingredient).permit(:name, :stock_quantity, :unit, :minimum_quantity, :category_id)
  end

  def authorize_manager!
    unless current_user.manager? || current_user.franchise_admin?
      redirect_to ingredients_path, alert: "Acesso negado ao controle de estoque."
    end
  end
  
end