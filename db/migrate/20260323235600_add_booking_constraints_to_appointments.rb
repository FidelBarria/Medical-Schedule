class AddBookingConstraintsToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_reference :appointments, :doctor_availability, foreign_key: true, index: { unique: true }

    change_column_default :appointments, :status, from: nil, to: 0

    reversible do |dir|
      dir.up do
        execute "UPDATE appointments SET status = 0 WHERE status IS NULL"
      end
    end

    change_column_null :appointments, :status, false

    add_index :appointments, %i[doctor_id date time], unique: true, name: "index_appointments_on_doctor_and_schedule"
  end
end
