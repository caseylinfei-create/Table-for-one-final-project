Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  devise_for :users

  # Home: the kitchen dashboard
  root({ :controller => "home", :action => "index" })

  # Routes for the Pantry item resource ("My fridge"):

  # CREATE
  post("/insert_pantry_item", { :controller => "pantry_items", :action => "create" })

  # READ
  get("/pantry_items", { :controller => "pantry_items", :action => "index" })

  # UPDATE
  post("/modify_pantry_item/:path_id", { :controller => "pantry_items", :action => "update" })

  # DELETE
  get("/delete_pantry_item/:path_id", { :controller => "pantry_items", :action => "destroy" })

  #------------------------------

  # Routes for the Recipe resource (read only, ranked for the signed-in user):

  # READ
  get("/recipes", { :controller => "recipes", :action => "index" })

  get("/recipes/:path_id", { :controller => "recipes", :action => "show" })

  #------------------------------

  # Routes for the Ingredient resource (read only catalog):

  # READ
  get("/ingredients", { :controller => "ingredients", :action => "index" })

  get("/ingredients/:path_id", { :controller => "ingredients", :action => "show" })

  #------------------------------

  # Routes for the Cook resource ("I cooked this" history):

  # CREATE
  post("/insert_cook", { :controller => "cooks", :action => "create" })

  # READ
  get("/cooks", { :controller => "cooks", :action => "index" })

  # DELETE
  get("/delete_cook/:path_id", { :controller => "cooks", :action => "destroy" })

  #------------------------------

  # Profile: pick your chef and name
  get("/profile", { :controller => "profiles", :action => "show" })

  post("/modify_profile", { :controller => "profiles", :action => "update" })
end
