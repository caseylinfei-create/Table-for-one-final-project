# How well one recipe fits what a user has right now.
# Plain Ruby (not a database table): built from a recipe and the user's pantry.
class RecipeMatch
  Line = Struct.new(:recipe_ingredient, :have, :status) do
    def ingredient = recipe_ingredient.ingredient
    def need = recipe_ingredient.quantity
    def optional? = recipe_ingredient.optional
    def seasoning? = ingredient.seasoning?
  end

  attr_reader :recipe, :lines

  # pantry: { ingredient_id => quantity }
  def initialize(recipe, pantry)
    @recipe = recipe
    @lines = recipe.recipe_ingredients.map do |ri|
      have = pantry.fetch(ri.ingredient_id, 0).to_d
      status =
        if ri.ingredient.seasoning? || ri.quantity.nil?
          have.positive? ? :have : :missing
        elsif have >= ri.quantity
          :have
        elsif have.positive?
          :short
        else
          :missing
        end
      Line.new(ri, have, status)
    end
  end

  # Ranks every recipe for a user, best first.
  def self.rank(recipes, user)
    pantry = user.pantry_quantities
    recipes.map { |r| new(r, pantry) }.sort_by { |m| [-m.score, m.recipe.minutes] }
  end

  def foods = lines.reject(&:seasoning?)
  def seasonings = lines.select(&:seasoning?)
  def core = foods.reject(&:optional?)

  def on_hand = foods.select { |l| l.status == :have }
  def to_get = core.reject { |l| l.status == :have }
  def optional_missing = foods.select { |l| l.optional? && l.status != :have }
  def missing_seasonings = seasonings.reject { |l| l.optional? || l.status == :have }

  # Share of the required ingredients you have, counting partial amounts (0.0 to 1.0).
  def coverage
    return 1.0 if core.empty?

    core.sum { |l| [l.have / l.need, 1].min.to_f } / core.size
  end

  def percent = (coverage * 100).round

  # Coverage first; each missing seasoning costs a little, since they are easy to get.
  def score = coverage * 100 - missing_seasonings.size * 3

  def ready? = to_get.empty? && missing_seasonings.empty?

  def verdict
    if ready? then "Ready to cook"
    elsif to_get.empty? then "Just need #{missing_seasonings.size == 1 ? "a seasoning" : "#{missing_seasonings.size} seasonings"}"
    elsif to_get.size <= 2 then "Missing #{to_get.size}"
    else "Needs a shop"
    end
  end
end
