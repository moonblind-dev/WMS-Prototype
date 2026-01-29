class CreateCycleCounts < ActiveRecord::Migration[8.1]
  def change
    create_table :cycle_counts do |t|
      t.string :count_number, limit: 30, null: false
      t.date :count_date, null: false
      t.string :status, limit: 20, default: 'scheduled', null: false
      t.references :location, foreign_key: true, null: true
      t.text :notes
      t.references :counted_by, foreign_key: { to_table: :users }, null: true
      t.datetime :completed_at

      t.timestamps
    end

    add_index :cycle_counts, :count_number, unique: true
    add_index :cycle_counts, :count_date
    add_index :cycle_counts, :status
  end
end
