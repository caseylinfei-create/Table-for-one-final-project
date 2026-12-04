class IngredientsController < ApplicationController
  def index
    @groups = Ingredient.grouped
    @owned = current_user.pantry_quantities

    render({ :template => "ingredient_templates/index" })
  end

  def show
    the_id = params.fetch("path_id")

    @the_ingredient = Ingredient.where({ :id => the_id }).at(0)

    if @the_ingredient.nil?
      redirect_to("/ingredients", { :alert => "Ingredient not found." })
      return
    end

    @my_item = current_user.pantry_items.where({ :ingredient_id => @the_ingredient.id }).at(0)
    recipes = @the_ingredient.recipes.includes({ :recipe_ingredients => :ingredient }).distinct
    @matches = RecipeMatch.rank(recipes, current_user)

    render({ :template => "ingredient_templates/show" })
  end
end
