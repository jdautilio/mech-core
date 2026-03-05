class CreateRoleUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :role_users, id: :uuid do |t|
      t.references :role, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid, index: true

      t.timestamps

      t.index [:role_id, :user_id], unique: true
    end
  end
end
