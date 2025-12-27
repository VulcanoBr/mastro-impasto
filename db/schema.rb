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

ActiveRecord::Schema[8.1].define(version: 2025_12_25_203344) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "cnpj"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.decimal "royalty_rate", precision: 8, scale: 2
    t.string "subdomain"
    t.datetime "updated_at", null: false
    t.index ["subdomain"], name: "index_accounts_on_subdomain"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "bundle_items", force: :cascade do |t|
    t.bigint "bundle_id", null: false
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.integer "quantity"
    t.bigint "size_id", null: false
    t.datetime "updated_at", null: false
    t.index ["bundle_id"], name: "index_bundle_items_on_bundle_id"
    t.index ["category_id"], name: "index_bundle_items_on_category_id"
    t.index ["size_id"], name: "index_bundle_items_on_size_id"
  end

  create_table "bundles", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "active"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.integer "price_cents"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_bundles_on_account_id"
  end

  create_table "categories", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_categories_on_account_id"
  end

  create_table "customers", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "address"
    t.string "city"
    t.string "complement"
    t.datetime "created_at", null: false
    t.string "name"
    t.string "neighborhood"
    t.string "number"
    t.string "phone"
    t.string "state"
    t.datetime "updated_at", null: false
    t.string "zip_code"
    t.index ["account_id"], name: "index_customers_on_account_id"
    t.index ["phone"], name: "index_customers_on_phone"
  end

  create_table "ingredients", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "category"
    t.integer "cost_price_cents"
    t.datetime "created_at", null: false
    t.decimal "minimum_quantity", precision: 10, scale: 3
    t.string "name"
    t.decimal "stock_quantity", precision: 10, scale: 3
    t.string "unit"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_ingredients_on_account_id"
  end

  create_table "leads", force: :cascade do |t|
    t.string "city"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name"
    t.text "notes"
    t.integer "status"
    t.datetime "updated_at", null: false
  end

  create_table "order_item_flavors", force: :cascade do |t|
    t.bigint "bundle_id"
    t.datetime "created_at", null: false
    t.bigint "order_item_id", null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["bundle_id"], name: "index_order_item_flavors_on_bundle_id"
    t.index ["order_item_id"], name: "index_order_item_flavors_on_order_item_id"
    t.index ["product_id"], name: "index_order_item_flavors_on_product_id"
  end

  create_table "order_item_selections", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "order_item_id", null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["order_item_id"], name: "index_order_item_selections_on_order_item_id"
    t.index ["product_id"], name: "index_order_item_selections_on_product_id"
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "observation"
    t.bigint "order_id", null: false
    t.integer "price_cents"
    t.integer "quantity", default: 1
    t.bigint "size_id"
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["size_id"], name: "index_order_items_on_size_id"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "customer_id"
    t.text "notes"
    t.string "payment_method"
    t.integer "status", default: 0
    t.integer "total_cents"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_orders_on_account_id"
    t.index ["customer_id"], name: "index_orders_on_customer_id"
  end

  create_table "payments", force: :cascade do |t|
    t.integer "amount_cents"
    t.string "barcode"
    t.datetime "created_at", null: false
    t.date "due_date"
    t.datetime "paid_at"
    t.string "payment_method"
    t.text "pix_code"
    t.integer "status"
    t.bigint "supply_order_id", null: false
    t.datetime "updated_at", null: false
    t.index ["supply_order_id"], name: "index_payments_on_supply_order_id"
  end

  create_table "product_prices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "price_cents", null: false
    t.bigint "product_id", null: false
    t.bigint "size_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_product_prices_on_product_id"
    t.index ["size_id"], name: "index_product_prices_on_size_id"
  end

  create_table "products", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "active", default: true
    t.integer "base_price_cents"
    t.bigint "category_id"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_products_on_account_id"
    t.index ["category_id"], name: "index_products_on_category_id"
  end

  create_table "recipes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "ingredient_id", null: false
    t.decimal "quantity", precision: 10, scale: 3
    t.bigint "recipeable_id"
    t.string "recipeable_type"
    t.datetime "updated_at", null: false
    t.index ["ingredient_id"], name: "index_recipes_on_ingredient_id"
    t.index ["recipeable_type", "recipeable_id"], name: "index_recipes_on_recipeable"
  end

  create_table "sizes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.decimal "multiplier", default: "1.0"
    t.string "name"
    t.integer "slices"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_sizes_on_account_id"
  end

  create_table "stock_movements", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "ingredient_id", null: false
    t.integer "movement_type"
    t.decimal "new_quantity"
    t.string "notes"
    t.bigint "origin_id", null: false
    t.string "origin_type", null: false
    t.decimal "previous_quantity"
    t.decimal "quantity"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_stock_movements_on_account_id"
    t.index ["ingredient_id"], name: "index_stock_movements_on_ingredient_id"
    t.index ["origin_type", "origin_id"], name: "index_stock_movements_on_origin"
  end

  create_table "supply_items", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.text "description"
    t.string "image_url"
    t.string "name", null: false
    t.integer "price_cents", null: false
    t.decimal "stock_quantity", precision: 10, scale: 3
    t.string "target_ingredient_name"
    t.decimal "target_quantity", precision: 10, scale: 3
    t.string "target_unit"
    t.string "unit"
    t.datetime "updated_at", null: false
  end

  create_table "supply_order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "price_cents"
    t.integer "quantity", default: 1
    t.bigint "supply_item_id", null: false
    t.bigint "supply_order_id", null: false
    t.datetime "updated_at", null: false
    t.index ["supply_item_id"], name: "index_supply_order_items_on_supply_item_id"
    t.index ["supply_order_id"], name: "index_supply_order_items_on_supply_order_id"
  end

  create_table "supply_orders", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.text "notes"
    t.integer "status", default: 0
    t.integer "total_cents"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_supply_orders_on_account_id"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object"
    t.text "object_changes"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "bundle_items", "bundles"
  add_foreign_key "bundle_items", "categories"
  add_foreign_key "bundle_items", "sizes"
  add_foreign_key "bundles", "accounts"
  add_foreign_key "categories", "accounts"
  add_foreign_key "customers", "accounts"
  add_foreign_key "ingredients", "accounts"
  add_foreign_key "order_item_flavors", "bundles"
  add_foreign_key "order_item_flavors", "order_items"
  add_foreign_key "order_item_flavors", "products"
  add_foreign_key "order_item_selections", "order_items"
  add_foreign_key "order_item_selections", "products"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "sizes"
  add_foreign_key "orders", "accounts"
  add_foreign_key "orders", "customers"
  add_foreign_key "payments", "supply_orders"
  add_foreign_key "product_prices", "products"
  add_foreign_key "product_prices", "sizes"
  add_foreign_key "products", "accounts"
  add_foreign_key "products", "categories"
  add_foreign_key "recipes", "ingredients"
  add_foreign_key "sizes", "accounts"
  add_foreign_key "stock_movements", "accounts"
  add_foreign_key "stock_movements", "ingredients"
  add_foreign_key "supply_order_items", "supply_items"
  add_foreign_key "supply_order_items", "supply_orders"
  add_foreign_key "supply_orders", "accounts"
  add_foreign_key "users", "accounts"
end
