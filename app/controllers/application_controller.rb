# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # ORDEM IMPORTANTE: 
  # 1. Autentica (descobre quem é o user)
  # 2. Define o Tenant (baseado no account_id do user)
  before_action :authenticate_user!
  before_action :set_tenant
  before_action :set_current_user
  before_action :set_paper_trail_whodunnit
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  def current_account
    Current.account
  end
  helper_method :current_account

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
  end

  # Redirecionamento após LOGIN
  def after_sign_in_path_for(resource)
    if resource.franchise_admin?
      headquarters_root_path
    else
      # Agora não usamos mais o tenant_root_url com subdomain
      tenant_root_path 
    end
  end

  # Redirecionamento após LOGOUT (Vai para a Home da PagesController)
  def after_sign_out_path_for(resource_or_scope)
    root_path
  end

  private

  def set_tenant
    # Se o usuário está logado, o sistema assume a conta vinculada a ele
    if user_signed_in?
      Current.account = current_user.account
    else
      Current.account = nil
    end
  end

  def set_current_user
    Current.user = current_user if user_signed_in?
  end

  def user_not_authorized
    flash[:alert] = "Você não tem permissão para realizar essa ação."
    redirect_back(fallback_location: root_path)
  end
end