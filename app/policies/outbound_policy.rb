class OutboundPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    admin_or_manager?
  end

  def update?
    admin_or_manager?
  end

  def destroy?
    admin?
  end

  def allocate?
    admin_or_manager?
  end

  def pick?
    admin_or_manager? || picker?
  end

  def pack?
    admin_or_manager? || packer?
  end

  def ship?
    admin_or_manager? || packer?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
