# frozen_string_literal: true

module API
  module V3
    class CapabilitiesController < APIController
      before_action :get_environment

      def index
        capabilities = authorized_scope(@environment.capabilities)
        render json: {
          result: capabilities.map { |capability| CapabilityPresenter.new(capability) }
        }
      end
    end
  end
end
