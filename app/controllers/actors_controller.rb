# frozen_string_literal: true

class ActorsController < ApplicationController
  before_action :get_environment
  before_action :get_actor, except: %i[new create]

  def new
    @actor = @environment.actors.build
    authorize! @actor
  end

  def create
    if params[:actor_id] && parent = authorized_scope(@environment.actors).friendly.find(params[:actor_id])
      @actor = @environment.actors.build(name: 'New sub-actor', abbreviation: 'new', parent:)
    else
      @actor = @environment.actors.build(actor_params)
    end

    authorize! @actor
    @actor.save

    redirect_to [:edit, @environment, @actor.root]
  end

  def show
    @networks = authorized_scope(@actor.networks).order(:name)
    @virtual_machines = authorized_scope(@environment.virtual_machines.where(actor: @actor.subtree_ids)).order(:name)
  end

  def edit
    authorize! @actor, to: :update?
  end

  def update
    authorize! @actor
    @actor.update(actor_params)
  end

  def destroy
    authorize! @actor
    return redirect_to [@environment, @actor], alert: "Cannot destroy, #{@actor.name} has dependencies" if !@actor.destroyable?

    Actor.transaction do
      @actor.role_bindings.destroy_all
      @actor.actor_number_configs.destroy_all
      @actor.destroy
      redirect_to @actor.parent ? [:edit, @environment, @actor.root] : @environment, notice: "Actor #{@actor.name} deleted"
    end
  end

  private
    def get_actor
      @actor = authorized_scope(@environment.actors).friendly.find(params[:id])
    end

    def actor_params
      params.require(:actor).permit(
        :name, :abbreviation, :description, :number,
        :parent_id, :default_visibility, :ui_color
      )
    end
end
