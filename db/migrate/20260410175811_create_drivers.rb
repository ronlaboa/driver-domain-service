class CreateDrivers < ActiveRecord::Migration[8.1]
  def change
    create_table :drivers do |t|
      t.string :driving_licence_number
      t.string :first_names
      t.string :last_name
      t.date :date_of_birth
      t.string :driving_licence_type

      t.timestamps
    end
  end
end
