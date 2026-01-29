class CreateInboundLines < ActiveRecord::Migration[8.1]
  def change
    create_table :inbound_lines do |t|
      t.references :inbound, null: false, foreign_key: true
      t.integer :line_number, null: false
      t.references :item, null: false, foreign_key: true
      t.integer :expected_quantity, null: false
      t.integer :received_quantity, null: false, default: 0
      t.integer :defect_quantity, null: false, default: 0
      t.references :location, foreign_key: true
      t.string :lot_number, limit: 50
      t.date :expiry_date
      t.string :status, null: false, default: 'pending', limit: 20
      t.text :notes

      t.timestamps
    end

    add_index :inbound_lines, [:inbound_id, :status]
    add_index :inbound_lines, :status
  end
end
