class Recipe < ApplicationRecord
  CUISINES = ["Chinese", "Japanese", "Korean", "Thai", "Western"]

  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipe_steps, -> { order(:position) }, dependent: :destroy
  has_many :cooks, dependent: :destroy
  has_many :ingredients, through: :recipe_ingredients
  has_many :cooked_by_users, through: :cooks, source: :user

  validates :name, presence: true
  validates :cuisine, inclusion: { in: CUISINES }
  validates :minutes, numericality: { greater_than: 0 }

  def photo?
    image_url.present?
  end
end
