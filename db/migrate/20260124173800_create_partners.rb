class CreatePartners < ActiveRecord::Migration[8.1]
  def change
    create_table :partners do |t|
      t.string :partner_code, null: false, limit: 50
      t.string :partner_type, null: false, limit: 20
      t.string :name, null: false, limit: 200
      t.string :business_number, limit: 20
      t.string :contact_name, limit: 100
      t.string :contact_phone, limit: 20
      t.string :contact_email, limit: 255
      t.string :address, limit: 500
      t.string :postal_code, limit: 10
      t.string :shipping_method, limit: 50
      t.text :notes
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :partners, :partner_code, unique: true
    add_index :partners, :partner_type
    add_index :partners, :name
    add_index :partners, :active
  end
end
