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

ActiveRecord::Schema[8.1].define(version: 2026_04_06_123000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"
  enable_extension "pgcrypto"

  create_table "role_users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "role_id", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["role_id", "user_id"], name: "index_role_users_on_role_id_and_user_id", unique: true
    t.index ["role_id"], name: "index_role_users_on_role_id"
    t.index ["user_id"], name: "index_role_users_on_user_id"
  end

  create_table "roles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "code", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_roles_on_code", unique: true
    t.index ["name"], name: "index_roles_on_name", unique: true
  end

  create_table "service_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "amount_paid", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.string "customer_notes"
    t.text "description"
    t.date "finish_date"
    t.string "internal_notes"
    t.decimal "labor_cost", precision: 10, scale: 2
    t.uuid "mechanic_id"
    t.integer "milage"
    t.boolean "paid", default: false
    t.decimal "parts_cost", precision: 10, scale: 2
    t.string "service_type"
    t.date "start_date"
    t.decimal "total_cost", precision: 10, scale: 2
    t.datetime "updated_at", null: false
    t.uuid "vehicle_id", null: false
    t.index ["mechanic_id"], name: "index_service_records_on_mechanic_id"
    t.index ["vehicle_id"], name: "index_service_records_on_vehicle_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "first_name"
    t.string "last_name"
    t.string "national_id"
    t.string "password_digest", null: false
    t.string "phone_number"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["email"], name: "index_users_on_email_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["first_name"], name: "index_users_on_first_name_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["last_name"], name: "index_users_on_last_name_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["national_id"], name: "index_users_on_national_id", unique: true
    t.index ["phone_number"], name: "index_users_on_phone_number_trgm", opclass: :gin_trgm_ops, using: :gin
  end

  create_table "vehicles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "brand"
    t.string "color"
    t.datetime "created_at", null: false
    t.string "license_plate"
    t.string "model"
    t.uuid "owner_id", null: false
    t.datetime "updated_at", null: false
    t.integer "year"
    t.index ["brand"], name: "index_vehicles_on_brand_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["color"], name: "index_vehicles_on_color_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["license_plate"], name: "index_vehicles_on_license_plate", unique: true
    t.index ["license_plate"], name: "index_vehicles_on_license_plate_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["model"], name: "index_vehicles_on_model_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["owner_id"], name: "index_vehicles_on_owner_id"
  end

  add_foreign_key "role_users", "roles"
  add_foreign_key "role_users", "users"
  add_foreign_key "service_records", "users", column: "mechanic_id"
  add_foreign_key "service_records", "vehicles"
  add_foreign_key "vehicles", "users", column: "owner_id"
end
