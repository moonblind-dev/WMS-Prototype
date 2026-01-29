class ReturnPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    user.role_admin? || user.role_manager?
  end

  def update?
    user.role_admin? || user.role_manager?
  end

  def destroy?
    user.role_admin?
  end

  def receive?
    user.role_admin? || user.role_manager? || user.role_operator?
  end

  def inspect?
    user.role_admin? || user.role_manager? || user.role_operator?
  end

  def complete?
    user.role_admin? || user.role_manager?
  end

  def cancel?
    user.role_admin? || user.role_manager?
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
