class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :doctor_id
      t.date :date
      t.time :time
      t.integer :status

      t.timestamps
    end
  end
end
