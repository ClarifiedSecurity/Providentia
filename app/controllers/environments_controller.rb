# frozen_string_literal: true

class EnvironmentsController < ApplicationController
  before_action :get_environment, :load_actors, only: %i[show edit update]

  def new
    @environment = Environment.new
    authorize! @environment
  end

  def create
    @environment = Environment.new(environment_params)
    @environment.services_read_only = false
    authorize! @environment

    if @environment.save
      @environment.role_bindings.create(role: :environment_admin, user_email: current_user.email)
      redirect_to @environment, notice: 'Environment was successfully created.'
    else
      render :new, status: 400
    end
  end

  def show
    authorize! @environment
    render Page::Environment::Component.new(@environment), content_type: 'text/html'
  end

  def edit
    authorize! @environment
    @role_bindings = authorized_scope(@environment.role_bindings).group_by(&:role)
    @access_form = AddAccessForm.new(@environment.role_bindings.build)
    @access_form.assignment_mode = :email
  end

  def update
    authorize! @environment
    if @environment.update environment_params
      redirect_to @environment, notice: 'Environment was successfully updated.'
    else
      render :edit, status: 400
    end
  end

  private
    def get_environment
      @environment = Environment.friendly.find(params[:id])
    end

    def load_actors
      @actors = authorized_scope(@environment.actors).arrange(order: :name)
    end

    def environment_params
      params.require(:environment).permit(:name, :abbreviation,
        :dev_resource_name, :dev_red_resource_name, :local_admin_resource_name,
        :services_read_only,
        :root_domain,
        :archived,
        :description
      )
    end
end
