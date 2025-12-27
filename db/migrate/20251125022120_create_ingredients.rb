class CreateIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name            # Ex: "Farinha de Trigo", "Queijo Mussarela"
      t.decimal :stock_quantity, precision: 10, scale: 3 # Ex: 50.500
      t.decimal :minimum_quantity, precision: 10, scale: 3
      t.integer :cost_price_cents
      t.string :unit            # Ex: "kg", "litro", "unidade"
      t.integer :category
      t.timestamps
    end
  end
end
