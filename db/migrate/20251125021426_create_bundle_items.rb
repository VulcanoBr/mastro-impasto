class CreateBundleItems < ActiveRecord::Migration[8.1]
  def change
    create_table :bundle_items do |t|
      t.references :bundle, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.references :size, null: false, foreign_key: true
      t.integer :quantity

      t.timestamps
    end
  end
end
