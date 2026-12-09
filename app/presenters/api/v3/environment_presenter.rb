# frozen_string_literal: true

module API
  module V3
    class EnvironmentPresenter < Struct.new(:environment)
      def as_json(_opts = nil)
        Rails.cache.fetch(['apiv3', environment.cache_key_with_version, environment.actors.cache_key_with_version]) do
          {
            id: environment.slug,
            name: environment.name,
            description: environment.description,
            actors: environment.actors.map do |actor|
              {
                id: actor.abbreviation,
                name: actor.name,
                numbered: { entries: actor.all_numbers },
                config_map: {}
              }
            end
          }
        end
      end
    end
  end
end
