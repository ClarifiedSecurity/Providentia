# frozen_string_literal: true

class ClonesController < ApplicationController
  before_action :get_environment

  def show
    @clone = CloneEnvironmentForm.new(environment_id: @environment.id)
  end

  def create
    authorize! @environment, to: :create?
    @clone = CloneEnvironmentForm.new(params[:clone])
    @clone.environment_id = @environment.id

    if @clone.save
      redirect_to root_path, flash: { notice: "Environment #{@environment.name} cloned to #{@clone.name}!" }
    else
      render :show, status: 400
    end
  end
end
