class Account < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :products, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :categories, dependent: :destroy
  has_many :sizes, dependent: :destroy
  
  has_many :ingredients, dependent: :destroy
  has_many :bundles, dependent: :destroy
  
  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true, format: { with: /\A[a-z0-9]+\z/, message: "apenas letras minúsculas e números" }
  validates :cnpj, presence: true
end
