# frozen_string_literal: true

module EnvironmentAssociatedPolicy
  extend ActiveSupport::Concern

  included do
    pre_check :allow_environment_admins!
  end

  private
    def allow_environment_admins!
      allow! if has_env_role? 'environment_admin'
    end

    def can_read_environment?
      allowed_to?(:show?, environment)
    end
end
