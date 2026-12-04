class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  CHEFS = {
    "wok" => "The Wok Toss",
    "market" => "The Market Run",
    "line" => "The Line Cook",
    "whisk" => "The Quiet Whisk",
    "noodle" => "The Noodle Puller",
    "shortcake" => "The Shortcake",
    "simmer" => "The Slow Simmer",
    "piper" => "The Piping Bag",
    "herb" => "The Herb Garden",
    "bakery" => "The Morning Bake",
  }

  has_many :pantry_items, dependent: :destroy
  has_many :cooks, dependent: :destroy
  has_many :ingredients, through: :pantry_items
  has_many :cooked_recipes, through: :cooks, source: :recipe

  validates :chef, inclusion: { in: CHEFS.keys }

  def display_name
    name.presence || email.split("@").first
  end

  def chef_title
    CHEFS.fetch(chef, CHEFS["shortcake"])
  end

  # { ingredient_id => quantity } for everything currently in this user's fridge.
  def pantry_quantities
    pantry_items.where("quantity > 0").pluck(:ingredient_id, :quantity).to_h
  end
end
