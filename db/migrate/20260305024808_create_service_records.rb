class CreateServiceRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :service_records, id: :uuid do |t|
      t.references :vehicle, null: false, foreign_key: true, type: :uuid
      t.references :mechanic, null: true, foreign_key: { to_table: :users }, type: :uuid

      t.integer :milage

      t.string :service_type
      t.text :description
      t.string :internal_notes
      t.string :customer_notes

      t.decimal :labor_cost, precision: 10, scale: 2
      t.decimal :parts_cost, precision: 10, scale: 2
      t.decimal :total_cost, precision: 10, scale: 2
      t.decimal :amount_paid, precision: 10, scale: 2
      t.boolean :paid, default: false
      t.timestamps
    end
  end
end
