class ProductPolicy < ApplicationPolicy
  def index?
    # Todo mundo logado pode ver a lista
    true 
  end

  def show?
    true
  end

  def create?
    # Só gerente da loja pode criar
    user.manager?
  end

  def new?
    create?
  end

  def update?
    # Só gerente pode editar
    user.manager?
  end

  def edit?
    update?
  end

  def destroy?
    # Só gerente pode apagar
    user.manager?
  end
end