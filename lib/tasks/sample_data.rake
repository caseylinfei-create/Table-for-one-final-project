desc "Fill the database tables with some sample data"
task({ sample_data: :environment }) do
  require "json"

  puts "Clearing old data..."
  Cook.delete_all
  PantryItem.delete_all
  RecipeStep.delete_all
  RecipeIngredient.delete_all
  Recipe.delete_all
  Ingredient.delete_all
  User.delete_all

  data = JSON.parse(File.read(Rails.root.join("lib", "sample_data", "table_for_one.json")))

  # ---------------------------------------------------------- ingredients
  # Foods carry a unit ("pc", "bunch", "pack"); seasonings just need to be on the shelf.
  ingredient_ids = {}
  data.fetch("ingredients").each do |row|
    ingredient = Ingredient.create!({ name: row.fetch("name"), category: row.fetch("category"), unit: row.fetch("unit") })
    ingredient_ids[row.fetch("key")] = ingredient.id
  end
  data.fetch("seasonings").each do |row|
    ingredient = Ingredient.create!({ name: row.fetch("name"), category: "seasoning", unit: nil })
    ingredient_ids[row.fetch("key")] = ingredient.id
  end
  puts "#{Ingredient.count} ingredients"

  # ---------------------------------------------------------- recipes
  heat_label = lambda do |heat|
    case heat
    when nil then nil
    when "Off" then "Heat off"
    when "Oven" then "Oven"
    else "#{heat} heat"
    end
  end

  data.fetch("recipes").each do |row|
    photo = row["photo"]
    source = row["source"]
    recipe = Recipe.create!({
      name: row.fetch("name"),
      cuisine: row.fetch("cuisine"),
      flavor: row.fetch("flavor"),
      minutes: row.fetch("minutes"),
      blurb: row.fetch("blurb"),
      note: row["note"],
      image_url: photo ? "photos/#{photo.fetch("file")}" : nil,
      photo_credit: photo ? "#{photo.fetch("source")}, #{photo.fetch("license")}" : nil,
      source_url: source ? source.fetch("url") : nil,
    })

    row.fetch("ingredients").each do |ing|
      RecipeIngredient.create!({
        recipe_id: recipe.id,
        ingredient_id: ingredient_ids.fetch(ing.fetch("key")),
        quantity: ing.fetch("quantity"),
        optional: ing.fetch("optional"),
      })
    end

    row.fetch("seasonings").each do |sea|
      RecipeIngredient.create!({
        recipe_id: recipe.id,
        ingredient_id: ingredient_ids.fetch(sea.fetch("key")),
        quantity: sea["amount"],
        unit: sea["unit"],
        optional: sea.fetch("optional"),
      })
    end

    row.fetch("steps").each_with_index do |step, index|
      temperature = step["c"] ? "#{step["c"]}°C / #{step["f"]}°F#{" #{step["label"].downcase}" if step["label"]}" : nil
      RecipeStep.create!({
        recipe_id: recipe.id,
        position: index + 1,
        title: step.fetch("title"),
        body: step.fetch("text").gsub(/\{\{\s*([^}]+?)\s*\}\}/, '\1'), # "{{120 ml}}" -> "120 ml" (written for one serving)
        heat: heat_label.call(step["heat"]),
        minutes: step["minutes"],
        temperature: temperature,
        note: step["note"],
      })
    end
  end
  puts "#{Recipe.count} recipes, #{RecipeIngredient.count} recipe ingredients, #{RecipeStep.count} steps"

  # ---------------------------------------------------------- demo users
  stock = lambda do |user, foods, seasonings|
    foods.each do |key, qty|
      PantryItem.create!({ user_id: user.id, ingredient_id: ingredient_ids.fetch(key), quantity: qty })
    end
    seasonings.each do |key|
      PantryItem.create!({ user_id: user.id, ingredient_id: ingredient_ids.fetch(key), quantity: 1 })
    end
  end

  casey = User.create!({ email: "casey@example.com", password: "password", name: "Casey", chef: "shortcake" })
  stock.call(
    casey,
    { "egg" => 3, "tomato" => 2, "scallion" => 3, "cooked-rice" => 1, "kimchi" => 1, "pork-belly" => 0.5,
      "spinach" => 3, "firm-tofu" => 1, "chicken-thigh" => 2, "onion" => 1, "cabbage" => 0.25 },
    ["oil", "salt", "sugar", "soy-sauce", "vinegar", "black-pepper", "garlic", "ginger", "sesame-oil", "cooking-wine", "cornstarch"],
  )

  sam = User.create!({ email: "sam@example.com", password: "password", name: "Sam", chef: "wok" })
  stock.call(
    sam,
    { "pasta" => 2, "cheese-slice" => 3, "milk" => 2, "mushroom" => 1, "lemon" => 1, "egg" => 2, "onion" => 1 },
    ["oil", "salt", "black-pepper", "garlic", "butter"],
  )

  # A few weeks of cooking history, so the History page has something to show.
  history = [
    [casey, "Mapo Tofu", 20], [casey, "Tomato & Egg Stir-fry", 16], [casey, "Kimchi Fried Rice", 12],
    [casey, "Gyudon", 9], [casey, "Tomato & Egg Stir-fry", 6], [casey, "Pad Kra Pao", 3], [casey, "Silky Scrambled Eggs", 1],
    [sam, "Creamy Mushroom Pasta", 5], [sam, "Spinach Omelette", 2],
  ]
  history.each do |user, recipe_name, days_ago|
    recipe = Recipe.find_by({ name: recipe_name })
    next if recipe.nil?

    Cook.create!({ user_id: user.id, recipe_id: recipe.id, created_at: days_ago.days.ago, updated_at: days_ago.days.ago })
  end

  puts "#{User.count} users (password: password), #{PantryItem.count} pantry items, #{Cook.count} cooks"
  puts "Sign in as casey@example.com / password"
end

desc "Load the sample data only when the database has no recipes yet (used on first deploy)"
task({ sample_data_if_empty: :environment }) do
  if Recipe.exists?
    puts "Recipes already loaded; skipping sample data."
  else
    Rake::Task["sample_data"].invoke
  end
end
