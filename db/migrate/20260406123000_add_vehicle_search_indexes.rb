class AddVehicleSearchIndexes < ActiveRecord::Migration[8.1]
  def change
    enable_extension :pg_trgm unless extension_enabled?(:pg_trgm)

    add_index :vehicles, :license_plate,
              name: "index_vehicles_on_license_plate_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :vehicles, :brand,
              name: "index_vehicles_on_brand_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :vehicles, :model,
              name: "index_vehicles_on_model_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :vehicles, :color,
              name: "index_vehicles_on_color_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :users, :first_name,
              name: "index_users_on_first_name_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :users, :last_name,
              name: "index_users_on_last_name_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :users, :email,
              name: "index_users_on_email_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
    add_index :users, :phone_number,
              name: "index_users_on_phone_number_trgm",
              using: :gin,
              opclass: :gin_trgm_ops,
              if_not_exists: true
  end
end
