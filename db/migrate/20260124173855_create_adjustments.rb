class CreateAdjustments < ActiveRecord::Migration[8.1]
  def change
    create_table :adjustments do |t|
      t.string :adjustment_number, null: false, limit: 30
      t.references :item, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.integer :before_quantity, null: false
      t.integer :adjustment_quantity, null: false
      t.integer :after_quantity, null: false
      t.string :lot_number, limit: 50
      t.string :reason_code, null: false, limit: 20
      t.text :reason_detail
      t.decimal :unit_price, precision: 15, scale: 2
      t.decimal :total_value, precision: 15, scale: 2
      t.string :status, null: false, default: 'pending', limit: 20
      t.boolean :requires_approval, null: false, default: false
      t.references :requested_by, null: false, foreign_key: { to_table: :users }
      t.references :approved_by, foreign_key: { to_table: :users }
      t.datetime :approved_at

      t.timestamps
    end

    add_index :adjustments, :adjustment_number, unique: true
    add_index :adjustments, :reason_code
    add_index :adjustments, :status
    add_index :adjustments, :requires_approval
    add_index :adjustments, :created_at
  end
end
