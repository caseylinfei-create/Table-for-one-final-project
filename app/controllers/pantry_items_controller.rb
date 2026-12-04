class PantryItemsController < ApplicationController
  def index
    @list_of_pantry_items = current_user.pantry_items.includes(:ingredient).order({ :updated_at => :desc })
    @groups = @list_of_pantry_items.group_by { |item| item.ingredient.category }
      .sort_by { |cat, _| Ingredient::CATEGORY_LABELS.keys.index(cat) || 99 }

    owned_ids = @list_of_pantry_items.map(&:ingredient_id)
    @addable_ingredients = Ingredient.where.not({ :id => owned_ids }).grouped

    render({ :template => "pantry_item_templates/index" })
  end

  # Adding something you already have tops up the amount instead of making a duplicate.
  def create
    the_ingredient = Ingredient.where({ :id => params.fetch("ingredient_id_param") }).at(0)
    amount = params.fetch("quantity_param", "1").to_d
    back_to = params.fetch("back_to", "/pantry_items")

    if the_ingredient.nil?
      redirect_to(back_to, { :alert => "Pick an ingredient first." })
      return
    end

    the_pantry_item = current_user.pantry_items.find_or_initialize_by({ :ingredient_id => the_ingredient.id })
    the_pantry_item.quantity = the_ingredient.seasoning? ? 1 : the_pantry_item.quantity.to_d + amount

    if the_pantry_item.valid?
      the_pantry_item.save
      redirect_to(back_to, { :notice => "#{the_ingredient.name} is in your #{the_ingredient.seasoning? ? "cupboard" : "fridge"}." })
    else
      redirect_to(back_to, { :alert => the_pantry_item.errors.full_messages.to_sentence })
    end
  end

  def update
    the_id = params.fetch("path_id")
    the_pantry_item = current_user.pantry_items.where({ :id => the_id }).at(0)

    if the_pantry_item.nil?
      redirect_to("/pantry_items", { :alert => "That item is not in your fridge." })
      return
    end

    the_pantry_item.quantity = params.fetch("quantity_param").to_d

    if the_pantry_item.quantity <= 0
      the_pantry_item.destroy
      redirect_to("/pantry_items", { :notice => "#{the_pantry_item.ingredient.name} is used up." })
    elsif the_pantry_item.valid?
      the_pantry_item.save
      redirect_to("/pantry_items", { :notice => "#{the_pantry_item.ingredient.name} updated." })
    else
      redirect_to("/pantry_items", { :alert => the_pantry_item.errors.full_messages.to_sentence })
    end
  end

  def destroy
    the_id = params.fetch("path_id")
    the_pantry_item = current_user.pantry_items.where({ :id => the_id }).at(0)

    the_pantry_item&.destroy

    redirect_to("/pantry_items", { :notice => "Removed from your fridge." })
  end
end
