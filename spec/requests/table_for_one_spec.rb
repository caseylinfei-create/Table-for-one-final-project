require "rails_helper"

# End-to-end checks of the main flows, run against the real sample data.
RSpec.describe "Table for One", type: :request do
  include Devise::Test::IntegrationHelpers

  before(:all) do
    Rails.application.load_tasks unless Rake::Task.task_defined?("sample_data")
    Rake::Task["sample_data"].reenable
    Rake::Task["sample_data"].invoke
  end

  after(:all) do
    [Cook, PantryItem, RecipeStep, RecipeIngredient, Recipe, Ingredient, User].each(&:delete_all)
  end

  let(:casey) { User.find_by!(email: "casey@example.com") }

  it "loads all the sample data" do
    expect(Recipe.count).to eq(70)
    expect(Ingredient.count).to eq(132)
    expect(RecipeStep.count).to be > 300
    expect(casey.pantry_items.count).to be > 10
  end

  it "sends signed-out visitors to sign in" do
    get "/"
    expect(response).to redirect_to("/users/sign_in")
    get "/users/sign_in"
    expect(response).to have_http_status(:ok)
    get "/users/sign_up"
    expect(response).to have_http_status(:ok)
  end

  it "renders every page for a signed-in user" do
    sign_in casey
    ["/", "/pantry_items", "/recipes", "/recipes?cuisine=Korean", "/recipes?ready=1", "/ingredients", "/cooks", "/profile"].each do |path|
      get path
      expect(response).to have_http_status(:ok), "#{path} returned #{response.status}"
    end
    Recipe.find_each do |recipe|
      get "/recipes/#{recipe.id}"
      expect(response).to have_http_status(:ok), "recipe #{recipe.name} returned #{response.status}"
    end
    Ingredient.limit(20).each do |ingredient|
      get "/ingredients/#{ingredient.id}"
      expect(response).to have_http_status(:ok)
    end
  end

  it "ranks ready recipes first" do
    sign_in casey
    matches = RecipeMatch.rank(Recipe.includes(recipe_ingredients: :ingredient), casey)
    expect(matches.first).to be_ready
    expect(matches.count(&:ready?)).to be >= 5
    get "/recipes"
    expect(response.body).to include("Ready to cook")
  end

  it "adds, tops up, changes and removes fridge items" do
    sign_in casey
    lemon = Ingredient.find_by!(name: "Lemon")
    post "/insert_pantry_item", params: { ingredient_id_param: lemon.id, quantity_param: "1" }
    post "/insert_pantry_item", params: { ingredient_id_param: lemon.id, quantity_param: "2" }
    item = casey.pantry_items.find_by!(ingredient_id: lemon.id)
    expect(item.quantity).to eq(3)

    post "/modify_pantry_item/#{item.id}", params: { quantity_param: "1.5" }
    expect(item.reload.quantity).to eq(1.5)

    post "/modify_pantry_item/#{item.id}", params: { quantity_param: "0" }
    expect(PantryItem.exists?(item.id)).to be(false)
  end

  it "cooking a recipe logs it and deducts from the fridge" do
    sign_in casey
    recipe = Recipe.find_by!(name: "Tomato & Egg Stir-fry")
    eggs_before = casey.pantry_items.joins(:ingredient).find_by!(ingredients: { name: "Egg" }).quantity
    egg_need = recipe.recipe_ingredients.joins(:ingredient).find_by!(ingredients: { name: "Egg" }).quantity

    expect { post "/insert_cook", params: { recipe_id_param: recipe.id } }.to change { casey.cooks.count }.by(1)
    expect(response).to redirect_to("/recipes/#{recipe.id}")
    follow_redirect!
    expect(response.body).to include("out of your fridge")

    eggs_after = casey.pantry_items.joins(:ingredient).find_by(ingredients: { name: "Egg" })&.quantity || 0
    expect(eggs_after).to eq(eggs_before - egg_need)
  end

  it "keeps each user's fridge private" do
    sam = User.find_by!(email: "sam@example.com")
    sign_in sam
    item = casey.pantry_items.first
    get "/delete_pantry_item/#{item.id}"
    expect(PantryItem.exists?(item.id)).to be(true)
  end

  it "saves the chosen chef" do
    sign_in casey
    post "/modify_profile", params: { name_param: "Casey", chef_param: "noodle" }
    expect(casey.reload.chef).to eq("noodle")
  end
end
