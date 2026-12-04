class RecipeIngredient < ApplicationRecord
  belongs_to :recipe
  belongs_to :ingredient

  validates :quantity, numericality: { greater_than: 0 }, allow_nil: true

  # The unit written on the recipe, or the ingredient's own unit.
  def display_unit
    unit.presence || ingredient.unit
  end
end
