class AddAnamnesisAnswersToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_column :appointments, :anamnesis_answers, :json, default: {}, null: false
  end
end
