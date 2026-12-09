# frozen_string_literal: true

class DashboardController < ApplicationController
  skip_before_action :load_environments

  def index
    @owned_specs_count = authorized_scope(current_user.customization_specs).count
    @latest_stuff = authorized_scope(current_user.virtual_machines).order(updated_at: :desc).distinct.limit(5)
    @environments = authorized_scope(Environment.active).order(name: :asc)
    role_bound_ex_ids = RoleBinding.for_user(current_user).pluck(:environment_id)

    @my_environments, @other_environments = @environments.partition do |ex|
      role_bound_ex_ids.include? ex.id
    end

    @archived_environments = authorized_scope(Environment.all)
      .order(archived: :asc, name: :asc)
      .where(archived: true)
  end
end
