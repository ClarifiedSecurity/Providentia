# frozen_string_literal: true

module API
  module V3
    class EnvironmentsController < APIController
      def index
        render json: {
          result: authorized_scope(Environment.all).map do |ex|
            {
              id: ex.slug,
              name: ex.name
            }
          end
        }
      end

      def show
        environment = authorized_scope(Environment.all).friendly.find(params[:id])

        render json: { result: EnvironmentPresenter.new(environment) }
      rescue ActiveRecord::RecordNotFound
        render_not_found
      end
    end
  end
end
