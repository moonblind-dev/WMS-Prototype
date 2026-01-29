class LocationPolicy < ApplicationPolicy
  def index?
    true # 모든 사용자가 조회 가능
  end

  def show?
    true # 모든 사용자가 상세 조회 가능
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
end
