module Headquarters
  class AccountsController < ApplicationController
    skip_before_action :set_tenant # Matriz não tem tenant fixo

    before_action :authorize_admin!

    def index
      @accounts = Account.order(created_at: :desc)
    end

    def new
      @account = Account.new
      # Prepara um user vazio para o formulário (não salva no banco ainda)
      @user = User.new 
    end

    def create
      # Instancia o serviço passando todos os parâmetros
      service = CreateFranchiseService.new(params)

      if service.call
        redirect_to headquarters_accounts_path, notice: "Franquia '#{service.account.name}' criada com sucesso!"
      else
        # Se falhou, recuperamos os objetos com erro para mostrar na view
        @account = service.account
        @user = service.user
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @account = Account.find(params[:id])
    end

    def update
      @account = Account.find(params[:id])
      if @account.update(account_params)
        redirect_to headquarters_accounts_path, notice: "Dados da franquia atualizados."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def authorize_admin!
      # Usamos a policy genérica ou passamos um símbolo
      authorize :headquarters, :index?
    end

    def account_params
      params.require(:account).permit(:name, :subdomain, :cnpj, :royalty_rate, :active)
    end
  end
end