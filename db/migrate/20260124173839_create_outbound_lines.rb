class CreateOutboundLines < ActiveRecord::Migration[8.1]
  def change
    create_table :outbound_lines do |t|
      t.references :outbound, null: false, foreign_key: true
      t.integer :line_number, null: false
      t.references :item, null: false, foreign_key: true
      t.integer :ordered_quantity, null: false
      t.integer :allocated_quantity, null: false, default: 0
      t.integer :picked_quantity, null: false, default: 0
      t.references :location, foreign_key: true
      t.string :lot_number, limit: 50
      t.string :status, null: false, default: 'pending', limit: 20
      t.integer :pick_sequence
      t.text :notes

      t.timestamps
    end

    add_index :outbound_lines, [:outbound_id, :status]
    add_index :outbound_lines, :status
    add_index :outbound_lines, :pick_sequence
  end
end
