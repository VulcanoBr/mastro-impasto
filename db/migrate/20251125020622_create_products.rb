class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :account, null: false, foreign_key: true
      t.references :category, foreign_key: true
      t.string :name         # Ex: "Calabresa", "Coca-Cola 2L"
      t.text :description
      t.boolean :active, default: true
      t.integer :base_price_cents 
      t.timestamps
    end
  end
end
