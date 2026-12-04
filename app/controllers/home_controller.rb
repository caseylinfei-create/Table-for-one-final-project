class HomeController < ApplicationController
  def index
    recipes = Recipe.includes({ :recipe_ingredients => :ingredient })
    matches = RecipeMatch.rank(recipes, current_user)

    @ready = matches.select(&:ready?).first(4)
    @almost = matches.reject(&:ready?).select { |m| m.to_get.size <= 1 }.first(4)
    @fridge_count = current_user.pantry_items.joins(:ingredient).where.not({ :ingredients => { :category => "seasoning" } }).count
    @seasoning_count = current_user.pantry_items.joins(:ingredient).where({ :ingredients => { :category => "seasoning" } }).count
    @cook_count = current_user.cooks.count
    @last_cook = current_user.cooks.includes(:recipe).order({ :created_at => :desc }).first

    render({ :template => "home_templates/index" })
  end
end
