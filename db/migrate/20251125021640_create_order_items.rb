class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :size, foreign_key: true # Nulo se for Bebida
      t.integer :quantity, default: 1
      t.integer :price_cents # Preço final calculado (Soma das metades ou preço unitário)
      t.string :observation
      t.timestamps
    end
  end
end
