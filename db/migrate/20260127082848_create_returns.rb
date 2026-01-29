class CreateReturns < ActiveRecord::Migration[8.1]
  def change
    create_table :returns do |t|
      t.string :return_number, limit: 30, null: false
      t.references :partner, foreign_key: true, null: false
      t.references :original_outbound, foreign_key: { to_table: :outbounds }, null: true
      t.date :return_date, null: false
      t.string :status, limit: 20, default: 'registered', null: false
      t.string :return_reason, limit: 100
      t.text :notes
      t.references :received_by, foreign_key: { to_table: :users }, null: true
      t.references :inspected_by, foreign_key: { to_table: :users }, null: true
      t.datetime :received_at
      t.datetime :inspected_at
      t.datetime :completed_at

      t.timestamps
    end

    add_index :returns, :return_number, unique: true
    add_index :returns, :return_date
    add_index :returns, :status
  end
end
