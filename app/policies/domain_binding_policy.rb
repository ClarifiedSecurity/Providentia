# frozen_string_literal: true

class DomainBindingPolicy < ApplicationPolicy
  include EnvironmentAssociatedPolicy

  def show?
    can_read_environment?
  end

  def create?
    has_env_role? %w(environment_net_dev)
  end

  def update?
    create?
  end

  def destroy?
    create?
  end

  relation_scope do |relation|
    next relation if user.super_admin?
    relation
      .distinct
      .joins(network: [:environment])
      .merge(Environment.for_user(user))
  end

  private
    def environment
      record.network.environment
    end
end
