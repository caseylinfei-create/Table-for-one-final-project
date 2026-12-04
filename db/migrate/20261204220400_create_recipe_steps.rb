class CreateRecipeSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :recipe_steps do |t|
      t.integer :recipe_id
      t.integer :position
      t.string :title
      t.text :body
      t.string :heat
      t.integer :minutes
      t.string :temperature
      t.text :note

      t.timestamps
    end
    add_index :recipe_steps, :recipe_id
  end
end
