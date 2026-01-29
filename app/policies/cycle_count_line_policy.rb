class CycleCountLinePolicy < ApplicationPolicy
  def update?
    true
  end

  def count?
    true
  end
end
