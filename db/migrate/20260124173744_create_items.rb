class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :item_code, null: false, limit: 50
      t.string :barcode, limit: 50
      t.string :name, null: false, limit: 200
      t.string :specification, limit: 200
      t.string :unit, null: false, limit: 20
      t.string :brand, limit: 100
      t.string :category, limit: 100
      t.decimal :width, precision: 10, scale: 2
      t.decimal :height, precision: 10, scale: 2
      t.decimal :depth, precision: 10, scale: 2
      t.decimal :weight, precision: 10, scale: 3
      t.decimal :unit_price, precision: 15, scale: 2
      t.integer :safety_stock, default: 0
      t.string :location_type, limit: 20
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :items, :item_code, unique: true
    add_index :items, :barcode
    add_index :items, :name
    add_index :items, :brand
    add_index :items, :category
    add_index :items, :active
  end
end
