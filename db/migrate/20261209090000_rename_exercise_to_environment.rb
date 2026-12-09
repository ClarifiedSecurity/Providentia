# frozen_string_literal: true

class RenameExerciseToEnvironment < ActiveRecord::Migration[8.1]
  CHILD_TABLES = %i[actors capabilities credential_sets domains networks role_bindings services virtual_machines].freeze

  def up
    rename_index :exercises, :index_exercises_on_abbreviation, :index_environments_on_abbreviation
    rename_index :exercises, :index_exercises_on_slug, :index_environments_on_slug
    rename_table :exercises, :environments

    CHILD_TABLES.each do |table|
      rename_index table, :"index_#{table}_on_exercise_id", :"index_#{table}_on_environment_id"
      rename_column table, :exercise_id, :environment_id
    end

    # PaperTrail history: item_type is constantized when loading versioned items
    execute "UPDATE versions SET item_type = 'Environment' WHERE item_type = 'Exercise'"
    # acts-as-taggable-on tenant strings built by CustomizationSpec#tenant_id
    execute "UPDATE taggings SET tenant = replace(tenant, 'exercise_', 'environment_') WHERE tenant LIKE 'exercise_%'"
  end

  def down
    execute "UPDATE taggings SET tenant = replace(tenant, 'environment_', 'exercise_') WHERE tenant LIKE 'environment_%'"
    execute "UPDATE versions SET item_type = 'Exercise' WHERE item_type = 'Environment'"
    rename_index :virtual_machines,
      :index_virtual_machines_on_name_and_environment_id,
      :index_virtual_machines_on_name_and_exercise_id
    CHILD_TABLES.each do |table|
      rename_index table, :"index_#{table}_on_environment_id", :"index_#{table}_on_exercise_id"
      rename_column table, :environment_id, :exercise_id
    end
    rename_index :environments, :index_environments_on_slug, :index_exercises_on_slug
    rename_index :environments, :index_environments_on_abbreviation, :index_exercises_on_abbreviation
    rename_table :environments, :exercises
  end
end
