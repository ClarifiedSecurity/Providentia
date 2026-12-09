# frozen_string_literal: true

module VmPage
  extend ActiveSupport::Concern

  private
    def preload_form_collections
      @system_owners = authorized_scope(User.all).join_role_bindings.where(role_bindings: { environment_id: @environment.id }).order(:name).load_async
      @capabilities = authorized_scope(@environment.capabilities).order(:name).load_async
      @actors = authorized_scope(@environment.actors, as: :vm_dev).or(Actor.where(id: @virtual_machine&.actor_id)).distinct
    end

    def preload_services
      @services = Hash.new { [] }

      @virtual_machine.customization_specs.reduce(@services) do |acc, spec|
        acc[spec.id] = authorized_scope(@environment.services).for_spec(spec)
        acc
      end
    end
end
