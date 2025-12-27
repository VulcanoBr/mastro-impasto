class CreateOrderItemSelections < ActiveRecord::Migration[8.1]
  def change
    create_table :order_item_selections do |t|
      t.references :order_item, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true

      t.timestamps
    end
  end
end
