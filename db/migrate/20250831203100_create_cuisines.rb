class CreateCuisines < ActiveRecord::Migration[7.2]
  def change
    create_table :cuisines do |t|
      t.string :name, null: false

      t.timestamps
    end

    add_index :cuisines, :name, unique: true
  end
end
