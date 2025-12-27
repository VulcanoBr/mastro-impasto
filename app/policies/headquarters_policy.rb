class HeadquartersPolicy < ApplicationPolicy
  # Quem pode ver a listagem? Apenas Admin da Matriz
  def index?
    user.franchise_admin?
  end

  # Quem pode ver detalhes?
  def show?
    user.franchise_admin?
  end

  # Quem pode criar/editar/apagar?
  def create?; update?; destroy?; end
  def new?; create?; end
  def edit?; update?; end
  def update?; user.franchise_admin?; end
  def destroy?; user.franchise_admin?; end
end