# frozen_string_literal: true

module API
  module V3
    class NetworksController < APIController
      before_action :get_environment

      def index
        networks = authorized_scope(@environment.networks)
        render json: {
          result: networks.map { |network| NetworkPresenter.new(network) }
        }
      end
    end
  end
end
