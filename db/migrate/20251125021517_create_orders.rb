class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :account, null: false, foreign_key: true
      t.references :customer, foreign_key: true
      t.integer :status, default: 0 # enum: { draft: 0, kitchen: 1, delivery: 2, completed: 3, canceled: 4 }
      t.integer :total_cents
      t.string :payment_method    # Ex: "credit_card", "pix"
      t.text :notes               # Observações gerais
      t.timestamps
    end
  end
end
