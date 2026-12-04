class Cook < ApplicationRecord
  belongs_to :user
  belongs_to :recipe

  # Records that the user cooked a recipe and takes what it used out of their fridge.
  # Seasonings stay on the shelf; foods are reduced by the recipe amount (never below zero).
  # Returns [cook, [[ingredient, amount_used], ...]].
  def self.record!(user, recipe)
    used = []
    cook = nil
    transaction do
      cook = create!(user: user, recipe: recipe)
      recipe.recipe_ingredients.includes(:ingredient).each do |ri|
        next if ri.ingredient.seasoning? || ri.quantity.nil?

        item = user.pantry_items.find_by(ingredient_id: ri.ingredient_id)
        next if item.nil? || item.quantity <= 0

        amount = [item.quantity, ri.quantity].min
        item.quantity -= amount
        item.quantity <= 0 ? item.destroy! : item.save!
        used << [ri.ingredient, amount]
      end
    end
    [cook, used]
  end
end
