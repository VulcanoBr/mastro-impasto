class CreateRecipes < ActiveRecord::Migration[8.1]
  def change
    create_table :recipes do |t|
      t.references :ingredient, null: false, foreign_key: true
      
      t.references :recipeable, polymorphic: true, index: true 
      
      t.decimal :quantity, precision: 10, scale: 3 # Quanto gasta deste ingrediente
      t.timestamps
    end
  end
end
