# frozen_string_literal: true

class VirtualMachinePolicy < ApplicationPolicy
  include EnvironmentAssociatedPolicy

  def index?
    can_read_environment?
  end

  def create?
    RoleBinding
      .for_user(user)
      .where(environment:, role: :actor_dev)
      .exists?
  end

  def show?
    accessible_through_actor_role? ||
      has_env_roles? ||
      can_read_environment? && record.visibility_public?
  end

  def update?
    RoleBinding
      .for_user(user)
      .where(environment:, role: :actor_dev, actor: record.actor&.root)
      .exists?
  end

  def destroy?
    update?
  end

  def duplicate? = update?

  relation_scope do |relation|
    next relation if user.super_admin?
    public_vm = VirtualMachine.arel_table[:visibility].eq(:public)
    in_same_env = VirtualMachine.arel_table[:environment_id].eq(RoleBinding.arel_table[:environment_id])
    env_role = in_same_env.and(RoleBinding.arel_table[:role].in([:environment_admin, :environment_service_dev]))
    actor_role = VirtualMachine.arel_table[:actor_id].in(RoleBinding.for_user(user).filter_map(&:actor).flat_map(&:subtree_ids).uniq)
    relation
      .joins(:environment)
      .merge(Environment.for_user(user))
      .where(
        public_vm
        .or(actor_role)
        .or(env_role)
      )
      .distinct
  end

  private
    def has_env_roles?
      has_env_role? %w(environment_service_dev)
    end
end
