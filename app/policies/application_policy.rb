class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    true
  end

  def show?
    true
  end

  def create?
    admin_or_manager?
  end

  def new?
    create?
  end

  def update?
    admin_or_manager?
  end

  def edit?
    update?
  end

  def destroy?
    admin?
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.all
    end

    private

    attr_reader :user, :scope
  end

  private

  def admin?
    user&.admin?
  end

  def admin_or_manager?
    user&.admin? || user&.manager?
  end

  def receiver?
    user&.receiver?
  end

  def picker?
    user&.picker?
  end

  def packer?
    user&.packer?
  end
end
