class CreateInventories < ActiveRecord::Migration[8.1]
  def change
    create_table :inventories do |t|
      t.references :item, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 0
      t.integer :allocated_quantity, null: false, default: 0
      t.string :lot_number, limit: 50
      t.date :expiry_date
      t.string :status, null: false, default: 'available', limit: 20
      t.integer :lock_version, null: false, default: 0

      t.timestamps
    end

    add_index :inventories, [:item_id, :location_id, :lot_number], unique: true, name: 'idx_inventories_item_location_lot'
    add_index :inventories, [:item_id, :status]
    add_index :inventories, :lot_number
    add_index :inventories, :expiry_date
    add_index :inventories, :status
    add_index :inventories, :updated_at
  end
end
