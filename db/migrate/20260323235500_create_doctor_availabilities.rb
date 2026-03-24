class CreateDoctorAvailabilities < ActiveRecord::Migration[8.1]
  def change
    create_table :doctor_availabilities do |t|
      t.references :doctor, null: false, foreign_key: { to_table: :users }
      t.date :available_on, null: false
      t.time :start_time, null: false

      t.timestamps
    end

    add_index :doctor_availabilities, %i[doctor_id available_on start_time], unique: true, name: "index_doctor_availabilities_on_unique_slot"
  end
end
