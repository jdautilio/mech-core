class CreateVehicles < ActiveRecord::Migration[8.1]
  def change
    create_table :vehicles, id: :uuid do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.string :license_plate, index: { unique: true }
      t.string :brand
      t.string :model
      t.integer :year
      t.string :color

      t.timestamps
    end
  end
end
