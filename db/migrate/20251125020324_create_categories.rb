class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name # Ex: "Pizzas Tradicionais", "Bebidas", "Pizzas Premium"
      t.timestamps
    end
  end
end
