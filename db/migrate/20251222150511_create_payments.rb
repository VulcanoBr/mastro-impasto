class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :supply_order, null: false, foreign_key: true
      t.integer :amount_cents
      t.integer :status
      t.string :payment_method
      t.string :barcode
      t.text :pix_code
      t.date :due_date
      t.datetime :paid_at

      t.timestamps
    end
  end
end
