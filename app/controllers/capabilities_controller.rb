# frozen_string_literal: true

class CapabilitiesController < ApplicationController
  before_action :get_environment
  before_action :get_capability, only: %i[show edit update destroy]

  def index
    @capabilities = authorized_scope(@environment.capabilities).order(:name)
  end

  def new
    @capability = @environment.capabilities.build
    authorize! @capability
  end

  def create
    @capability = @environment.capabilities.build(capability_params)
    authorize! @capability

    if @capability.save
      redirect_to [:edit, @capability.environment, @capability], notice: 'Capability was successfully created.'
    else
      render :new, status: 400
    end
  end

  def show; end

  def update
    if @capability.update capability_params
      redirect_to [:edit, @capability.environment, @capability], notice: 'Capability was successfully updated.'
    else
      render :show, status: 400
    end
  end

  def destroy
    if @capability.destroy
      redirect_to [@environment, :capabilities], notice: 'Capability was successfully destroyed.'
    else
      redirect_to [@environment, :capabilities], flash: { error: @capability.errors.full_messages.join(', ') }
    end
  end

  private
    def capability_params
      params.require(:capability).permit(:name, :description, actor_ids: [])
    end

    def get_capability
      @capability = @environment.capabilities.friendly.find(params[:id])
      authorize! @capability
    end
end
