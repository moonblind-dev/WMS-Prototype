class CreateTransfers < ActiveRecord::Migration[8.1]
  def change
    create_table :transfers do |t|
      t.string :transfer_number, null: false, limit: 30
      t.references :item, null: false, foreign_key: true
      t.references :from_location, null: false, foreign_key: { to_table: :locations }
      t.references :to_location, null: false, foreign_key: { to_table: :locations }
      t.integer :quantity, null: false
      t.string :lot_number, limit: 50
      t.string :status, null: false, default: 'pending', limit: 20
      t.string :reason, limit: 200
      t.references :requested_by, foreign_key: { to_table: :users }
      t.references :completed_by, foreign_key: { to_table: :users }
      t.datetime :requested_at, null: false
      t.datetime :completed_at

      t.timestamps
    end

    add_index :transfers, :transfer_number, unique: true
    add_index :transfers, :status
    add_index :transfers, :requested_at
  end
end
