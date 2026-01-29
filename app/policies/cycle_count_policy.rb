class CycleCountPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    user.admin? || user.manager?
  end

  def update?
    user.admin? || user.manager?
  end

  def destroy?
    user.admin?
  end

  def start?
    user.admin? || user.manager?
  end

  def complete?
    user.admin? || user.manager?
  end

  def cancel?
    user.admin? || user.manager?
  end
end
