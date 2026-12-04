class CreateCooks < ActiveRecord::Migration[8.1]
  def change
    create_table :cooks do |t|
      t.integer :user_id
      t.integer :recipe_id

      t.timestamps
    end
    add_index :cooks, :user_id
    add_index :cooks, :recipe_id
  end
end
