class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: :uuid do |t|
      t.string :email, index: { unique: true }
      t.string :password_digest, null: false

      t.string :first_name
      t.string :last_name
      t.string :national_id, index: { unique: true }

      t.string :phone_number

      t.timestamps
    end
  end
end
