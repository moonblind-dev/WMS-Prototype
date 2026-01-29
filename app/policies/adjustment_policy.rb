class AdjustmentPolicy < ApplicationPolicy
  def index?
    admin_or_manager?
  end

  def show?
    admin_or_manager?
  end

  def create?
    admin_or_manager?
  end

  def update?
    admin_or_manager? && record.pending?
  end

  def destroy?
    admin? && record.pending?
  end

  def approve?
    admin_or_manager?
  end

  def reject?
    admin_or_manager?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.manager?
        scope.all
      else
        scope.none
      end
    end
  end
end
