class CreateFranchiseService
  attr_reader :account, :user

  def initialize(params)
    @params = params
    @account = nil
    @user = nil
  end

  def call
    ActiveRecord::Base.transaction do
      # 1. Cria a Conta (Loja)
      @account = Account.new(account_params)
      @account.save!

      # 2. Cria o Usuário Gerente vinculado à Conta
      @user = User.new(user_params)
      @user.account = @account
      @user.role = :manager # Define como Gerente
      @user.save!
    end

    true
  rescue ActiveRecord::RecordInvalid => e
    # Se der erro, a transação desfaz tudo, e retornamos false
    # Os erros ficam populados nos objetos @account ou @user
    false
  end

  private

  def account_params
    @params.require(:account).permit(:name, :subdomain, :cnpj, :royalty_rate)
  end

  def user_params
    # O user vem aninhado ou separado nos params, vamos assumir separado para clareza
    @params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end