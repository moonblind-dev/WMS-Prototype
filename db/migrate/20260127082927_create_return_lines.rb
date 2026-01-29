class CreateReturnLines < ActiveRecord::Migration[8.1]
  def change
    create_table :return_lines do |t|
      t.references :return, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.integer :expected_quantity, null: false, default: 0
      t.integer :received_quantity, default: 0
      t.string :condition, limit: 20, default: 'pending', null: false
      t.string :disposition, limit: 20
      t.string :lot_number, limit: 50
      t.text :notes

      t.timestamps
    end

    add_index :return_lines, [:return_id, :item_id]
  end
end
