class ReturnLinePolicy < ApplicationPolicy
  def update?
    user.role_admin? || user.role_manager? || user.role_operator?
  end

  def receive?
    user.role_admin? || user.role_manager? || user.role_operator?
  end

  def inspect_line?
    user.role_admin? || user.role_manager? || user.role_operator?
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
