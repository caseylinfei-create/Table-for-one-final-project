class RecipesController < ApplicationController
  def index
    @cuisine = params.fetch("cuisine", "")
    @only_ready = params.fetch("ready", "") == "1"

    matching_recipes = Recipe.includes({ :recipe_ingredients => :ingredient })
    if Recipe::CUISINES.include?(@cuisine)
      matching_recipes = matching_recipes.where({ :cuisine => @cuisine })
    end

    @matches = RecipeMatch.rank(matching_recipes, current_user)
    @ready_count = @matches.count(&:ready?)
    @matches = @matches.select(&:ready?) if @only_ready

    render({ :template => "recipe_templates/index" })
  end

  def show
    the_id = params.fetch("path_id")

    matching_recipes = Recipe.includes({ :recipe_ingredients => :ingredient }).where({ :id => the_id })

    @the_recipe = matching_recipes.at(0)

    if @the_recipe.nil?
      redirect_to("/recipes", { :alert => "Recipe not found." })
      return
    end

    @match = RecipeMatch.new(@the_recipe, current_user.pantry_quantities)
    @my_cooks = current_user.cooks.where({ :recipe_id => @the_recipe.id }).order({ :created_at => :desc })

    render({ :template => "recipe_templates/show" })
  end
end
