class CreateAnamnesisTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :anamnesis_templates do |t|
      t.references :doctor, null: false, foreign_key: { to_table: :users }, index: { unique: true }
      t.string :title, null: false
      t.json :questions_data, default: [], null: false

      t.timestamps
    end
  end
end
