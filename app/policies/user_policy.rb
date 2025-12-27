class UserPolicy < ApplicationPolicy
  def index?
    user.manager? || user.franchise_admin?
  end

  def create?
    user.manager?
  end

  def destroy?
    user.manager?
  end
end