class CreateSizes < ActiveRecord::Migration[8.1]
  def change
    create_table :sizes do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name         # Ex: "Grande", "Broto", "Gigante"
      t.integer :slices      # Ex: 8 fatias
      t.decimal :multiplier, default: 1.0 # Para lógica de preço (opcional)
      t.timestamps
    end
  end
end
