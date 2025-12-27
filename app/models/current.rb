class Current < ActiveSupport::CurrentAttributes
  # Cria métodos de acesso: Current.account e Current.user
  attribute :account, :user

  # Método auxiliar para verificar se temos um tenant setado
  def account_present?
    account.present?
  end
end