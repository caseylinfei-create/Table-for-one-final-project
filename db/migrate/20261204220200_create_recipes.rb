class CreateRecipes < ActiveRecord::Migration[8.1]
  def change
    create_table :recipes do |t|
      t.string :name
      t.string :cuisine
      t.string :flavor
      t.integer :minutes
      t.text :blurb
      t.text :note
      t.string :image_url
      t.string :photo_credit
      t.string :source_url

      t.timestamps
    end
  end
end
