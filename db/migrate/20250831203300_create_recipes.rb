class CreateRecipes < ActiveRecord::Migration[7.2]
  def change
    create_table :recipes do |t|
      t.string :title, null: false
      t.integer :cook_time_minutes
      t.integer :prep_time_minutes
      t.decimal :ratings, precision: 3, scale: 2
      t.string :image_url
      t.string :author
      t.text :instructions
      t.integer :ingredients_count, default: 0
      t.references :category, null: false, foreign_key: true, index: true
      t.references :cuisine, null: true, foreign_key: true, index: true

      t.timestamps
    end

    add_index :recipes, :title
    add_index :recipes, :ratings
    add_index :recipes, :ingredients_count
  end
end
