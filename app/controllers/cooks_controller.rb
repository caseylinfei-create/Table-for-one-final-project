class CooksController < ApplicationController
  def index
    @list_of_cooks = current_user.cooks.includes(:recipe).order({ :created_at => :desc })
    @by_cuisine = @list_of_cooks.group_by { |c| c.recipe.cuisine }.transform_values(&:count).sort_by { |_, n| -n }

    render({ :template => "cook_templates/index" })
  end

  def create
    the_recipe = Recipe.where({ :id => params.fetch("recipe_id_param") }).at(0)

    if the_recipe.nil?
      redirect_to("/recipes", { :alert => "Recipe not found." })
      return
    end

    _the_cook, used = Cook.record!(current_user, the_recipe)

    message =
      if used.empty?
        "Nice! #{the_recipe.name} is in your history."
      else
        "Enjoy! Took #{used.map { |ing, amt| "#{helpers.format_amount(amt, ing.unit)} #{ing.name.downcase}" }.to_sentence} out of your fridge."
      end

    redirect_to("/recipes/#{the_recipe.id}", { :notice => message })
  end

  def destroy
    the_id = params.fetch("path_id")
    the_cook = current_user.cooks.where({ :id => the_id }).at(0)

    the_cook&.destroy

    redirect_to("/cooks", { :notice => "Removed from your history." })
  end
end
