class InboundPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    admin_or_manager? || receiver?
  end

  def update?
    admin_or_manager? || receiver?
  end

  def destroy?
    admin?
  end

  def receive?
    admin_or_manager? || receiver?
  end

  def putaway?
    admin_or_manager? || receiver?
  end

  def complete?
    admin_or_manager? || receiver?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
