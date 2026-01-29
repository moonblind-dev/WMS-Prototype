# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_01_27_082927) do
  create_table "adjustments", force: :cascade do |t|
    t.string "adjustment_number", limit: 30, null: false
    t.integer "adjustment_quantity", null: false
    t.integer "after_quantity", null: false
    t.datetime "approved_at"
    t.integer "approved_by_id"
    t.integer "before_quantity", null: false
    t.datetime "created_at", null: false
    t.integer "item_id", null: false
    t.integer "location_id", null: false
    t.string "lot_number", limit: 50
    t.string "reason_code", limit: 20, null: false
    t.text "reason_detail"
    t.integer "requested_by_id", null: false
    t.boolean "requires_approval", default: false, null: false
    t.string "status", limit: 20, default: "pending", null: false
    t.decimal "total_value", precision: 15, scale: 2
    t.decimal "unit_price", precision: 15, scale: 2
    t.datetime "updated_at", null: false
    t.index ["adjustment_number"], name: "index_adjustments_on_adjustment_number", unique: true
    t.index ["approved_by_id"], name: "index_adjustments_on_approved_by_id"
    t.index ["created_at"], name: "index_adjustments_on_created_at"
    t.index ["item_id"], name: "index_adjustments_on_item_id"
    t.index ["location_id"], name: "index_adjustments_on_location_id"
    t.index ["reason_code"], name: "index_adjustments_on_reason_code"
    t.index ["requested_by_id"], name: "index_adjustments_on_requested_by_id"
    t.index ["requires_approval"], name: "index_adjustments_on_requires_approval"
    t.index ["status"], name: "index_adjustments_on_status"
  end

  create_table "cycle_count_lines", force: :cascade do |t|
    t.integer "counted_quantity"
    t.datetime "created_at", null: false
    t.integer "cycle_count_id", null: false
    t.integer "difference", default: 0
    t.integer "expected_quantity", default: 0, null: false
    t.integer "inventory_id", null: false
    t.text "notes"
    t.string "status", limit: 20, default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["cycle_count_id"], name: "index_cycle_count_lines_on_cycle_count_id"
    t.index ["inventory_id"], name: "index_cycle_count_lines_on_inventory_id"
    t.index ["status"], name: "index_cycle_count_lines_on_status"
  end

  create_table "cycle_counts", force: :cascade do |t|
    t.datetime "completed_at"
    t.date "count_date", null: false
    t.string "count_number", limit: 30, null: false
    t.integer "counted_by_id"
    t.datetime "created_at", null: false
    t.integer "location_id"
    t.text "notes"
    t.string "status", limit: 20, default: "scheduled", null: false
    t.datetime "updated_at", null: false
    t.index ["count_date"], name: "index_cycle_counts_on_count_date"
    t.index ["count_number"], name: "index_cycle_counts_on_count_number", unique: true
    t.index ["counted_by_id"], name: "index_cycle_counts_on_counted_by_id"
    t.index ["location_id"], name: "index_cycle_counts_on_location_id"
    t.index ["status"], name: "index_cycle_counts_on_status"
  end

  create_table "inbound_lines", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "defect_quantity", default: 0, null: false
    t.integer "expected_quantity", null: false
    t.date "expiry_date"
    t.integer "inbound_id", null: false
    t.integer "item_id", null: false
    t.integer "line_number", null: false
    t.integer "location_id"
    t.string "lot_number", limit: 50
    t.text "notes"
    t.integer "received_quantity", default: 0, null: false
    t.string "status", limit: 20, default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["inbound_id", "status"], name: "index_inbound_lines_on_inbound_id_and_status"
    t.index ["inbound_id"], name: "index_inbound_lines_on_inbound_id"
    t.index ["item_id"], name: "index_inbound_lines_on_item_id"
    t.index ["location_id"], name: "index_inbound_lines_on_location_id"
    t.index ["status"], name: "index_inbound_lines_on_status"
  end

  create_table "inbounds", force: :cascade do |t|
    t.string "container_number", limit: 50
    t.datetime "created_at", null: false
    t.integer "created_by_id"
    t.date "expected_date", null: false
    t.string "inbound_number", limit: 30, null: false
    t.text "notes"
    t.integer "partner_id", null: false
    t.string "po_number", limit: 50
    t.date "received_date"
    t.integer "received_quantity", default: 0, null: false
    t.string "status", limit: 20, default: "scheduled", null: false
    t.integer "total_lines", default: 0, null: false
    t.integer "total_quantity", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "updated_by_id"
    t.index ["created_at"], name: "index_inbounds_on_created_at"
    t.index ["created_by_id"], name: "index_inbounds_on_created_by_id"
    t.index ["expected_date"], name: "index_inbounds_on_expected_date"
    t.index ["inbound_number"], name: "index_inbounds_on_inbound_number", unique: true
    t.index ["partner_id"], name: "index_inbounds_on_partner_id"
    t.index ["po_number"], name: "index_inbounds_on_po_number"
    t.index ["received_date"], name: "index_inbounds_on_received_date"
    t.index ["status", "expected_date"], name: "index_inbounds_on_status_and_expected_date"
    t.index ["status"], name: "index_inbounds_on_status"
    t.index ["updated_by_id"], name: "index_inbounds_on_updated_by_id"
  end

  create_table "inventories", force: :cascade do |t|
    t.integer "allocated_quantity", default: 0, null: false
    t.datetime "created_at", null: false
    t.date "expiry_date"
    t.integer "item_id", null: false
    t.integer "location_id", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "lot_number", limit: 50
    t.integer "quantity", default: 0, null: false
    t.string "status", limit: 20, default: "available", null: false
    t.datetime "updated_at", null: false
    t.index ["expiry_date"], name: "index_inventories_on_expiry_date"
    t.index ["item_id", "location_id", "lot_number"], name: "idx_inventories_item_location_lot", unique: true
    t.index ["item_id", "status"], name: "index_inventories_on_item_id_and_status"
    t.index ["item_id"], name: "index_inventories_on_item_id"
    t.index ["location_id"], name: "index_inventories_on_location_id"
    t.index ["lot_number"], name: "index_inventories_on_lot_number"
    t.index ["status"], name: "index_inventories_on_status"
    t.index ["updated_at"], name: "index_inventories_on_updated_at"
  end

  create_table "items", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "barcode", limit: 50
    t.string "brand", limit: 100
    t.string "category", limit: 100
    t.datetime "created_at", null: false
    t.decimal "depth", precision: 10, scale: 2
    t.decimal "height", precision: 10, scale: 2
    t.string "item_code", limit: 50, null: false
    t.string "location_type", limit: 20
    t.string "name", limit: 200, null: false
    t.integer "safety_stock", default: 0
    t.string "specification", limit: 200
    t.string "unit", limit: 20, null: false
    t.decimal "unit_price", precision: 15, scale: 2
    t.datetime "updated_at", null: false
    t.decimal "weight", precision: 10, scale: 3
    t.decimal "width", precision: 10, scale: 2
    t.index ["active"], name: "index_items_on_active"
    t.index ["barcode"], name: "index_items_on_barcode"
    t.index ["brand"], name: "index_items_on_brand"
    t.index ["category"], name: "index_items_on_category"
    t.index ["item_code"], name: "index_items_on_item_code", unique: true
    t.index ["name"], name: "index_items_on_name"
  end

  create_table "locations", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "aisle", limit: 10
    t.string "barcode", limit: 50, null: false
    t.string "bin", limit: 10
    t.datetime "created_at", null: false
    t.decimal "current_weight", precision: 10, scale: 3
    t.string "level", limit: 10
    t.string "location_code", limit: 50, null: false
    t.string "location_type", limit: 20, default: "general", null: false
    t.integer "max_capacity"
    t.decimal "max_weight", precision: 10, scale: 3
    t.string "rack", limit: 10
    t.datetime "updated_at", null: false
    t.string "zone", limit: 20, null: false
    t.index ["active"], name: "index_locations_on_active"
    t.index ["aisle"], name: "index_locations_on_aisle"
    t.index ["barcode"], name: "index_locations_on_barcode", unique: true
    t.index ["location_code"], name: "index_locations_on_location_code", unique: true
    t.index ["location_type"], name: "index_locations_on_location_type"
    t.index ["zone"], name: "index_locations_on_zone"
  end

  create_table "outbound_lines", force: :cascade do |t|
    t.integer "allocated_quantity", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "item_id", null: false
    t.integer "line_number", null: false
    t.integer "location_id"
    t.string "lot_number", limit: 50
    t.text "notes"
    t.integer "ordered_quantity", null: false
    t.integer "outbound_id", null: false
    t.integer "pick_sequence"
    t.integer "picked_quantity", default: 0, null: false
    t.string "status", limit: 20, default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_outbound_lines_on_item_id"
    t.index ["location_id"], name: "index_outbound_lines_on_location_id"
    t.index ["outbound_id", "status"], name: "index_outbound_lines_on_outbound_id_and_status"
    t.index ["outbound_id"], name: "index_outbound_lines_on_outbound_id"
    t.index ["pick_sequence"], name: "index_outbound_lines_on_pick_sequence"
    t.index ["status"], name: "index_outbound_lines_on_status"
  end

  create_table "outbounds", force: :cascade do |t|
    t.string "carrier", limit: 50
    t.datetime "created_at", null: false
    t.integer "created_by_id"
    t.date "expected_date", null: false
    t.text "notes"
    t.string "order_number", limit: 50
    t.string "outbound_number", limit: 30, null: false
    t.integer "partner_id", null: false
    t.integer "picked_quantity", default: 0, null: false
    t.integer "priority", default: 5, null: false
    t.date "shipped_date"
    t.text "shipping_address"
    t.string "status", limit: 20, default: "received", null: false
    t.integer "total_lines", default: 0, null: false
    t.integer "total_quantity", default: 0, null: false
    t.string "tracking_number", limit: 50
    t.datetime "updated_at", null: false
    t.integer "updated_by_id"
    t.index ["created_at"], name: "index_outbounds_on_created_at"
    t.index ["created_by_id"], name: "index_outbounds_on_created_by_id"
    t.index ["expected_date"], name: "index_outbounds_on_expected_date"
    t.index ["order_number"], name: "index_outbounds_on_order_number"
    t.index ["outbound_number"], name: "index_outbounds_on_outbound_number", unique: true
    t.index ["partner_id"], name: "index_outbounds_on_partner_id"
    t.index ["priority"], name: "index_outbounds_on_priority"
    t.index ["shipped_date"], name: "index_outbounds_on_shipped_date"
    t.index ["status", "expected_date"], name: "index_outbounds_on_status_and_expected_date"
    t.index ["status"], name: "index_outbounds_on_status"
    t.index ["tracking_number"], name: "index_outbounds_on_tracking_number"
    t.index ["updated_by_id"], name: "index_outbounds_on_updated_by_id"
  end

  create_table "partners", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "address", limit: 500
    t.string "business_number", limit: 20
    t.string "contact_email", limit: 255
    t.string "contact_name", limit: 100
    t.string "contact_phone", limit: 20
    t.datetime "created_at", null: false
    t.string "name", limit: 200, null: false
    t.text "notes"
    t.string "partner_code", limit: 50, null: false
    t.string "partner_type", limit: 20, null: false
    t.string "postal_code", limit: 10
    t.string "shipping_method", limit: 50
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_partners_on_active"
    t.index ["name"], name: "index_partners_on_name"
    t.index ["partner_code"], name: "index_partners_on_partner_code", unique: true
    t.index ["partner_type"], name: "index_partners_on_partner_type"
  end

  create_table "return_lines", force: :cascade do |t|
    t.string "condition", limit: 20, default: "pending", null: false
    t.datetime "created_at", null: false
    t.string "disposition", limit: 20
    t.integer "expected_quantity", default: 0, null: false
    t.integer "item_id", null: false
    t.string "lot_number", limit: 50
    t.text "notes"
    t.integer "received_quantity", default: 0
    t.integer "return_id", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_return_lines_on_item_id"
    t.index ["return_id", "item_id"], name: "index_return_lines_on_return_id_and_item_id"
    t.index ["return_id"], name: "index_return_lines_on_return_id"
  end

  create_table "returns", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "inspected_at"
    t.integer "inspected_by_id"
    t.text "notes"
    t.integer "original_outbound_id"
    t.integer "partner_id", null: false
    t.datetime "received_at"
    t.integer "received_by_id"
    t.date "return_date", null: false
    t.string "return_number", limit: 30, null: false
    t.string "return_reason", limit: 100
    t.string "status", limit: 20, default: "registered", null: false
    t.datetime "updated_at", null: false
    t.index ["inspected_by_id"], name: "index_returns_on_inspected_by_id"
    t.index ["original_outbound_id"], name: "index_returns_on_original_outbound_id"
    t.index ["partner_id"], name: "index_returns_on_partner_id"
    t.index ["received_by_id"], name: "index_returns_on_received_by_id"
    t.index ["return_date"], name: "index_returns_on_return_date"
    t.index ["return_number"], name: "index_returns_on_return_number", unique: true
    t.index ["status"], name: "index_returns_on_status"
  end

  create_table "transfers", force: :cascade do |t|
    t.datetime "completed_at"
    t.integer "completed_by_id"
    t.datetime "created_at", null: false
    t.integer "from_location_id", null: false
    t.integer "item_id", null: false
    t.string "lot_number", limit: 50
    t.integer "quantity", null: false
    t.string "reason", limit: 200
    t.datetime "requested_at", null: false
    t.integer "requested_by_id"
    t.string "status", limit: 20, default: "pending", null: false
    t.integer "to_location_id", null: false
    t.string "transfer_number", limit: 30, null: false
    t.datetime "updated_at", null: false
    t.index ["completed_by_id"], name: "index_transfers_on_completed_by_id"
    t.index ["from_location_id"], name: "index_transfers_on_from_location_id"
    t.index ["item_id"], name: "index_transfers_on_item_id"
    t.index ["requested_at"], name: "index_transfers_on_requested_at"
    t.index ["requested_by_id"], name: "index_transfers_on_requested_by_id"
    t.index ["status"], name: "index_transfers_on_status"
    t.index ["to_location_id"], name: "index_transfers_on_to_location_id"
    t.index ["transfer_number"], name: "index_transfers_on_transfer_number", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.string "name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role", default: "picker", null: false
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object", limit: 1073741823
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "adjustments", "items"
  add_foreign_key "adjustments", "locations"
  add_foreign_key "adjustments", "users", column: "approved_by_id"
  add_foreign_key "adjustments", "users", column: "requested_by_id"
  add_foreign_key "cycle_count_lines", "cycle_counts"
  add_foreign_key "cycle_count_lines", "inventories"
  add_foreign_key "cycle_counts", "locations"
  add_foreign_key "cycle_counts", "users", column: "counted_by_id"
  add_foreign_key "inbound_lines", "inbounds"
  add_foreign_key "inbound_lines", "items"
  add_foreign_key "inbound_lines", "locations"
  add_foreign_key "inbounds", "partners"
  add_foreign_key "inbounds", "users", column: "created_by_id"
  add_foreign_key "inbounds", "users", column: "updated_by_id"
  add_foreign_key "inventories", "items"
  add_foreign_key "inventories", "locations"
  add_foreign_key "outbound_lines", "items"
  add_foreign_key "outbound_lines", "locations"
  add_foreign_key "outbound_lines", "outbounds"
  add_foreign_key "outbounds", "partners"
  add_foreign_key "outbounds", "users", column: "created_by_id"
  add_foreign_key "outbounds", "users", column: "updated_by_id"
  add_foreign_key "return_lines", "items"
  add_foreign_key "return_lines", "returns"
  add_foreign_key "returns", "outbounds", column: "original_outbound_id"
  add_foreign_key "returns", "partners"
  add_foreign_key "returns", "users", column: "inspected_by_id"
  add_foreign_key "returns", "users", column: "received_by_id"
  add_foreign_key "transfers", "items"
  add_foreign_key "transfers", "locations", column: "from_location_id"
  add_foreign_key "transfers", "locations", column: "to_location_id"
  add_foreign_key "transfers", "users", column: "completed_by_id"
  add_foreign_key "transfers", "users", column: "requested_by_id"
end
