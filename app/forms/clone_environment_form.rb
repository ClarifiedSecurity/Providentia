# frozen_string_literal: true

class CloneEnvironmentForm < Patterns::Form
  param_key 'clone'

  attribute :environment_id, Integer
  attribute :name, String
  attribute :abbreviation, String

  validate :target_does_not_exist?

  def source_name
    source_environment.name
  end

  def source_abbreviation
    source_environment.abbreviation
  end

  private
    def persist
      CloneEnvironment.result_for(environment_id, attributes)
    end

    def target_does_not_exist?
      if Environment.where(name: name).exists?
        errors.add(:name, "An environment with the name '#{name}' already exists.")
      end
      if Environment.where(abbreviation: abbreviation).exists?
        errors.add(:abbreviation, "An environment with the abbreviation '#{abbreviation}' already exists.")
      end
    end

    def source_environment
      @source_environment ||= Environment.find(environment_id)
    end
end
