class CreateBundles < ActiveRecord::Migration[8.1]
  def change
    create_table :bundles do |t|
      t.string :name
      t.text :description
      t.integer :price_cents
      t.boolean :active
      t.references :account, null: false, foreign_key: true

      t.timestamps
    end
  end
end
