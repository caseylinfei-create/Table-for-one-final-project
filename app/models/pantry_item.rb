class PantryItem < ApplicationRecord
  belongs_to :user
  belongs_to :ingredient

  validates :quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :ingredient_id, uniqueness: { scope: :user_id, message: "is already in your fridge" }
end
