class Ingredient < ApplicationRecord
  CATEGORY_LABELS = {
    "vegetables" => "Vegetables",
    "fruits" => "Fruit",
    "meat" => "Meat",
    "seafood" => "Seafood",
    "eggs-dairy" => "Eggs & dairy",
    "tofu-beans" => "Tofu & beans",
    "grains" => "Rice, noodles & bread",
    "frozen" => "Frozen",
    "other" => "Other",
    "seasoning" => "Seasonings & sauces",
  }

  has_many :pantry_items, dependent: :destroy
  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipes, through: :recipe_ingredients
  has_many :users, through: :pantry_items

  validates :name, presence: true, uniqueness: true
  validates :category, inclusion: { in: CATEGORY_LABELS.keys }

  scope :seasonings, -> { where(category: "seasoning") }
  scope :foods, -> { where.not(category: "seasoning") }

  def seasoning?
    category == "seasoning"
  end

  def category_label
    CATEGORY_LABELS.fetch(category, category.to_s.humanize)
  end

  # Ingredients grouped by category, in the order of CATEGORY_LABELS.
  def self.grouped
    all.order(:name).group_by(&:category).sort_by { |cat, _| CATEGORY_LABELS.keys.index(cat) || 99 }
  end
end
