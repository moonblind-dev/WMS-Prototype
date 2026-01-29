class CreateOutbounds < ActiveRecord::Migration[8.1]
  def change
    create_table :outbounds do |t|
      t.string :outbound_number, null: false, limit: 30
      t.references :partner, null: false, foreign_key: true
      t.string :order_number, limit: 50
      t.date :expected_date, null: false
      t.date :shipped_date
      t.string :status, null: false, default: 'received', limit: 20
      t.integer :priority, null: false, default: 5
      t.integer :total_lines, null: false, default: 0
      t.integer :total_quantity, null: false, default: 0
      t.integer :picked_quantity, null: false, default: 0
      t.string :tracking_number, limit: 50
      t.string :carrier, limit: 50
      t.text :shipping_address
      t.text :notes
      t.references :created_by, foreign_key: { to_table: :users }
      t.references :updated_by, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :outbounds, :outbound_number, unique: true
    add_index :outbounds, :order_number
    add_index :outbounds, :expected_date
    add_index :outbounds, :shipped_date
    add_index :outbounds, :status
    add_index :outbounds, :priority
    add_index :outbounds, :tracking_number
    add_index :outbounds, [:status, :expected_date]
    add_index :outbounds, :created_at
  end
end
