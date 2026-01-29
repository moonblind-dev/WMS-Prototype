class CreateInbounds < ActiveRecord::Migration[8.1]
  def change
    create_table :inbounds do |t|
      t.string :inbound_number, null: false, limit: 30
      t.references :partner, null: false, foreign_key: true
      t.string :po_number, limit: 50
      t.string :container_number, limit: 50
      t.date :expected_date, null: false
      t.date :received_date
      t.string :status, null: false, default: 'scheduled', limit: 20
      t.integer :total_lines, null: false, default: 0
      t.integer :total_quantity, null: false, default: 0
      t.integer :received_quantity, null: false, default: 0
      t.text :notes
      t.references :created_by, foreign_key: { to_table: :users }
      t.references :updated_by, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :inbounds, :inbound_number, unique: true
    add_index :inbounds, :po_number
    add_index :inbounds, :expected_date
    add_index :inbounds, :received_date
    add_index :inbounds, :status
    add_index :inbounds, [:status, :expected_date]
    add_index :inbounds, :created_at
  end
end
