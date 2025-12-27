# app/controllers/recipes_controller.rb
class RecipesController < ApplicationController
  def index
    # Listamos produtos e tamanhos que possuem receitas
    @products = Product.includes(recipes: :ingredient).where.associated(:recipes).distinct
    @sizes = Size.includes(recipes: :ingredient).where.associated(:recipes).distinct
  end
end