class CreateStockMovements < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_movements do |t|
      t.references :ingredient, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.decimal :quantity
      t.decimal :previous_quantity
      t.decimal :new_quantity
      t.integer :movement_type
      t.references :origin, polymorphic: true, null: false
      t.string :notes

      t.timestamps
    end
  end
end
