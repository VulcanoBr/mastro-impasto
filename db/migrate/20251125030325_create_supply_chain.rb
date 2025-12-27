class CreateSupplyChain < ActiveRecord::Migration[8.1]
  def change
    # Catálogo da Matriz (Produtos que a franquia pode comprar)
    create_table :supply_items do |t|
      t.string :name, null: false
      t.text :description
      t.string :unit # ex: "Fardo", "Caixa", "Unidade"
      t.integer :price_cents, null: false # Preço de venda para o franqueado
      t.string :image_url # Opcional
      t.boolean :active, default: true
      t.string :target_ingredient_name
      t.decimal :target_quantity, precision: 10, scale: 3
      t.decimal :stock_quantity, precision: 10, scale: 3
      t.string :target_unit
      t.timestamps
    end

    # O Pedido de Compra (Franqueado -> Matriz)
    create_table :supply_orders do |t|
      t.references :account, null: false, foreign_key: true # Quem comprou
      t.integer :status, default: 0 # pending, approved, shipped, delivered, canceled
      t.integer :total_cents
      t.text :notes
      t.timestamps
    end

    # Itens do Pedido
    create_table :supply_order_items do |t|
      t.references :supply_order, null: false, foreign_key: true
      t.references :supply_item, null: false, foreign_key: true
      t.integer :quantity, default: 1
      t.integer :price_cents # Preço congelado no momento da compra
      t.timestamps
    end
  end
end