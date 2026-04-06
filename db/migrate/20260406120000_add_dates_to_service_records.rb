class AddDatesToServiceRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :service_records, :start_date, :date
    add_column :service_records, :finish_date, :date
  end
end
