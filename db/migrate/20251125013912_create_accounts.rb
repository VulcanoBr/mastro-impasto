class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.string :name, null: false          # Ex: "Pizza Cloud Moema"
      t.string :subdomain, index: true     # Ex: "moema" (para separar via URL)
      t.string :cnpj
      t.boolean :active, default: true
      t.decimal :royalty_rate, precision: 8, scale: 2 # Ex: 5.00 (%)

      t.timestamps
    end
  end
end
