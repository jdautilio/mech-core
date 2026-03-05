class AddCodeToRoles < ActiveRecord::Migration[8.1]
  def up
    add_column :roles, :code, :integer, null: true

    # Populate the code column with unique integer values
    execute <<-SQL.squish
      UPDATE roles
      SET code = subquery.rn
      FROM (
        SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS rn
        FROM roles
      ) AS subquery
      WHERE roles.id = subquery.id;
    SQL

    change_column_null :roles, :code, false
    add_index :roles, :code, unique: true
  end

  def down
    remove_index :roles, :code
    remove_column :roles, :code
  end
end
