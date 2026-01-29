class CreateLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :locations do |t|
      t.string :location_code, null: false, limit: 50
      t.string :barcode, null: false, limit: 50
      t.string :zone, null: false, limit: 20
      t.string :aisle, limit: 10
      t.string :rack, limit: 10
      t.string :level, limit: 10
      t.string :bin, limit: 10
      t.string :location_type, null: false, default: 'general', limit: 20
      t.integer :max_capacity
      t.decimal :current_weight, precision: 10, scale: 3
      t.decimal :max_weight, precision: 10, scale: 3
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :locations, :location_code, unique: true
    add_index :locations, :barcode, unique: true
    add_index :locations, :zone
    add_index :locations, :aisle
    add_index :locations, :location_type
    add_index :locations, :active
  end
end
