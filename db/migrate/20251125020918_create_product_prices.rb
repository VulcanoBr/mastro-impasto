class CreateProductPrices < ActiveRecord::Migration[8.1]
  def change
    create_table :product_prices do |t|
      t.references :product, null: false, foreign_key: true
      t.references :size, null: false, foreign_key: true
      t.integer :price_cents, null: false # Ex: 6000 (R$ 60,00)
      t.timestamps
    end
  end
end
