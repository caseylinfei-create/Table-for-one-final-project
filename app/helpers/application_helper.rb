module ApplicationHelper
  FRACTIONS = { 0.25 => "¼", 0.33 => "⅓", 0.5 => "½", 0.67 => "⅔", 0.75 => "¾", 0.125 => "⅛" }
  PLURALS = { "bunch" => "bunches", "pinch" => "pinches" }
  NO_PLURAL = ["pc", "tsp", "tbsp", "g", "ml"]

  # 1.5, "clove" => "1½ cloves"; 0.25, "pack" => "¼ pack"
  def format_amount(quantity, unit)
    return "to taste" if quantity.nil?

    q = quantity.to_f
    whole = q.floor
    part = (q - whole).round(3)
    frac = FRACTIONS.find { |k, _| (k - part).abs < 0.03 }&.last
    number =
      if part.zero? then whole.to_s
      elsif frac then (whole.zero? ? "" : whole.to_s) + frac
      else q.round(2).to_s.sub(/\.?0+\z/, "")
      end
    return number if unit.blank?

    label = unit.to_s
    label = PLURALS.fetch(label, "#{label}s") if q > 1 && !NO_PLURAL.include?(label)
    "#{number} #{label}"
  end

  def recipe_image(recipe, css_class: "dish-img")
    if recipe.photo?
      image_tag(recipe.image_url, { :alt => recipe.name, :class => css_class, :loading => "lazy" })
    else
      # No photo yet: a little diner menu card with the dish name instead.
      content_tag(:div, { :class => "#{css_class} dish-img--placeholder dish-#{recipe.cuisine.downcase}", :role => "img", :"aria-label" => recipe.name }) do
        content_tag(:span, { :class => "ph-card" }) do
          content_tag(:span, recipe.cuisine, { :class => "ph-cuisine" }) +
            content_tag(:span, recipe.name, { :class => "ph-name" }) +
            content_tag(:span, "photo coming soon", { :class => "ph-note" })
        end
      end
    end
  end

  def chef_image(user, css_class: "chef")
    image_tag("chefs/#{user.chef}.webp", { :alt => user.chef_title, :class => css_class })
  end

  def nav_link(label, path)
    active = current_page?(path) || (path != "/" && request.path.start_with?(path))
    link_to(label, path, { :class => "nav-link#{" is-active" if active}", :"aria-current" => (active ? "page" : nil) })
  end
end
