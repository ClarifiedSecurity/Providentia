# frozen_string_literal: true

module ServicePage
  extend ActiveSupport::Concern

  included do
    before_action :preload_collections
  end

  private
    def preload_collections
      Current.networks_cache = authorized_scope(@environment.networks)
        .order(:name)
        .includes(:actor)
        .load_async
      Current.vm_cache = authorized_scope(@environment.customization_specs)
        .order(:name)
        .includes(virtual_machine: :actor)
        .load_async
    end
end
