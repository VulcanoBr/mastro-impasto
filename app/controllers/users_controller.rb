class UsersController < ApplicationController
  # Garante que só quem está logado acessa
  before_action :authenticate_user! 
  
  # Garante que só Gerentes criam usuários (use Pundit se preferir)
  before_action :ensure_manager!

  def index
    # Lista usuários APENAS desta loja (graças ao account_id)
    @users = current_account.users.order(:name)
    authorize User
  end

  def new
    @user = User.new
    authorize @user # Checa UserPolicy#new?
  end

  def create
    @user = User.new(user_params)
    @user.account = current_account # Vincula à loja atual
    @user.password = "mudar123" # Senha padrão inicial (ou gere aleatória)

    if @user.save
      redirect_to users_path, notice: "Funcionário criado. Senha inicial: mudar123"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @user = User.find(params[:id])
    authorize @user
    if @user == current_user
      redirect_to users_path, alert: "Você não pode se excluir."
    else
      @user.destroy
      redirect_to users_path, notice: "Funcionário removido."
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :role)
  end

  def ensure_manager!
    unless current_user.manager? || current_user.franchise_admin?
      redirect_to root_path, alert: "Acesso negado."
    end
  end
end