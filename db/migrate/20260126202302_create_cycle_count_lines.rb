class CreateCycleCountLines < ActiveRecord::Migration[8.1]
  def change
    create_table :cycle_count_lines do |t|
      t.references :cycle_count, null: false, foreign_key: true
      t.references :inventory, null: false, foreign_key: true
      t.integer :expected_quantity, null: false, default: 0
      t.integer :counted_quantity
      t.integer :difference, default: 0
      t.string :status, limit: 20, default: 'pending', null: false
      t.text :notes

      t.timestamps
    end

    add_index :cycle_count_lines, :status
  end
end
