class Lead < ApplicationRecord

  enum :status, { novo: 0, em_contato: 1, qualificado: 2, convertido: 3, descartado: 4 }, default: :novo

  validates :name, :email, :city, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  
end
