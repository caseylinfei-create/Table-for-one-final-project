# Table for One

**The problem:** people who cook for one buy groceries in family-size packs, forget what is in the fridge, and end up throwing food away because no recipe fits "two eggs, half a cabbage and some kimchi".

**Solved looks like:** I open the app, it already knows what is in my fridge, and it tells me what I can cook tonight for one person. When I cook, the fridge updates itself.

## What it does

- **My fridge:** add groceries with rough amounts (2 eggs, ½ cabbage), adjust with + and −, remove what is gone. Seasonings sit on the shelf.
- **What can I cook?** All 70 recipes ranked by how much of each one you already have, with a cuisine filter and a "ready to cook" switch.
- **Recipe page:** an order-ticket list of what is on hand, what to buy and what is optional, then numbered steps with heat, time and food-safety temperatures. Every recipe is written for one serving.
- **I cooked this:** logs the meal and takes the ingredients it used out of your fridge, so the suggestions change.
- **History:** every meal you cooked, with a by-cuisine breakdown.
- **Profile:** pick one of ten clay chefs to keep you company.

## Domain model

| Table | Columns | Associations |
|---|---|---|
| users (Devise) | email, name, chef | has many pantry_items, cooks; has many ingredients through pantry_items; has many cooked_recipes through cooks |
| ingredients | name, category, unit | has many pantry_items, recipe_ingredients; has many recipes through recipe_ingredients |
| pantry_items | user_id, ingredient_id, quantity | belongs to user, ingredient |
| recipes | name, cuisine, flavor, minutes, blurb, note, image_url, photo_credit, source_url | has many recipe_ingredients, recipe_steps, cooks |
| recipe_ingredients | recipe_id, ingredient_id, quantity, unit, optional | belongs to recipe, ingredient |
| recipe_steps | recipe_id, position, title, body, heat, minutes, temperature, note | belongs to recipe |
| cooks | user_id, recipe_id | belongs to user, recipe |

The ranking lives in `app/models/recipe_match.rb`: coverage is the share of required ingredients you have (partial amounts count partly), and each missing seasoning costs a little because seasonings are easy to get.

## Run it

```bash
bin/setup               # first time only
rails db:migrate
rails sample_data       # 70 recipes, 132 ingredients, 2 demo users with fridges and history
bin/server
```

Sign in as **casey@example.com** / **password** (or sam@example.com / password).

## Credits

Recipes adapted and rewritten for one from [HowToCook](https://github.com/Anduin2017/HowToCook) (Unlicense, public domain), which also supplied the 19 dish photos. Chef illustrations by the author.
