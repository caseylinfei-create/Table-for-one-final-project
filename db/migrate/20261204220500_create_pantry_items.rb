class CreatePantryItems < ActiveRecord::Migration[8.1]
  def change
    create_table :pantry_items do |t|
      t.integer :user_id
      t.integer :ingredient_id
      t.decimal :quantity

      t.timestamps
    end
    add_index :pantry_items, [:user_id, :ingredient_id], unique: true
  end
end
