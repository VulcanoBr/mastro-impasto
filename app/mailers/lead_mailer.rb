class LeadMailer < ApplicationMailer
  default from: 'expansao@mastroimpasto.com'

  def welcome_email(lead)
    @lead = lead
    mail(to: @lead.email, subject: "🍕 Bem-vindo à Família Mastro Impasto!")
  end
end