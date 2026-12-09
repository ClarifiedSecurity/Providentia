# frozen_string_literal: true

module API
  module V3
    class ServicesController < APIController
      before_action :get_environment

      def index
        services = authorized_scope(@environment.services)
        scope = authorized_scope(@environment.customization_specs)
        render json: {
          result: services.map { |service| ServicePresenter.new(service, scope) }
        }
      end

      def show
        service = authorized_scope(@environment.services).find_by(name: params[:id])
        scope = authorized_scope(@environment.customization_specs)
        return render_not_found unless service

        render json: {
          result: ServicePresenter.new(service, scope)
        }
      end
    end
  end
end
