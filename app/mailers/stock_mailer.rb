# app/mailers/stock_mailer.rb
class StockMailer < ApplicationMailer
  default from: 'alertas@mastroimpasto.com'

  def low_stock_alert(ingredient)
    @ingredient = ingredient
    @account = ingredient.account
    @manager = @account.users.find_by(role: :manager)

    return unless @manager

    mail(
      to: @manager.email,
      subject: "⚠️ ALERTA: Estoque Crítico - #{@ingredient.name}"
    )
  end
end