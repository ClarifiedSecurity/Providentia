# frozen_string_literal: true

class Layout::Header::ActionBar::Component < ApplicationViewComponent
  include ViewComponentContrib::StyleVariants

  Modal = Data.define(:title, :url)
  Action = Data.define(:text, :icon, :url, :delete, :modal) do
    def initialize(text:, icon:, url:, delete: nil, modal: nil)
      super(text:, icon:, url:, delete:, modal:)
    end

    def color
      if delete
        :danger
      else
        :regular
      end
    end

    def data_parameters
      if delete
        { turbo_method: 'delete', turbo_confirm: "Are you sure you want to delete this #{delete}?" }
      elsif modal
        { action: 'click->dialog#open', dialog_target: 'trigger' }
      else
        {}
      end
    end
  end

  ENABLED_CLASSES = [
    Environment,
    VirtualMachine,
    Network,
    Capability,
    Service,
    Actor,
    OperatingSystem
  ].freeze

  EDITABLE_CLASSES = [
    Environment,
    Network,
    Capability,
    Service,
    Actor,
    OperatingSystem
  ].freeze

  PREVIEWABLE_CLASSES = [
    Environment,
    VirtualMachine,
    Network,
    Capability,
    Service
  ]

  style do
    base {
      %w[
        inline-flex
        items-center
        justify-center
        px-2
        py-1
        gap-0.5
        text-xs
        font-medium
        shadow-sm
        font-medium
        focus:z-10
        focus:ring-2
      ]
    }
    variants {
      color {
        regular {
          %w[
            text-slate-700
            bg-transparent
            hover:bg-slate-700
            hover:text-white
            focus:ring-gray-500
            focus:bg-gray-900
            focus:text-white
            dark:border-white
            dark:text-white
            dark:hover:text-white
            dark:hover:bg-gray-700
            dark:focus:bg-gray-700
          ]
        }
        danger {
          %w[bg-red-700 text-white hover:bg-red-500]
        }
      }
    }
  end

  def initialize(item:)
    @item = item
  end

  def actions
    [
      edit,
      api_preview,
      duplicate,
      delete
    ].compact
  end

  private
    def render?
      ENABLED_CLASSES.include?(@item.class) && actions.any?
    end

    def edit
      if EDITABLE_CLASSES.include?(@item.class) && helpers.allowed_to?(:update?, @item)
        Action.new(
          text: 'Edit',
          icon: 'fa-pen-to-square',
          url: edit_url
        )
      end
    end

    def api_preview
      return if !PREVIEWABLE_CLASSES.include?(@item.class)
      Action.new(
        text: 'API Preview',
        icon: 'fa-code',
        url: 'javascript:;',
        modal: Modal.new(
          title: 'API Preview',
          url: "/api_preview/#{environment.to_param}/#{@item.class.model_name.singular_route_key}/#{@item.to_param}"
        )
      )
    end

    def duplicate
      if @item.is_a?(VirtualMachine) && helpers.allowed_to?(:duplicate?, @item)
        Action.new(
          text: 'Duplicate', icon: 'fa-clone',
          url: url_for([exercise, @item, :duplicate])
        )
      end
    end

    def delete
      if helpers.allowed_to?(:destroy?, @item) && ![Environment, OperatingSystem].include?(@item.class)
        Action.new(
          text: 'Delete',
          icon: 'fa-times-circle',
          url: destroy_url,
          delete: @item.class.name.downcase
        )
      end
    end

    def edit_url
      case @item
      when Environment
        url_for([:edit, environment])
      when OperatingSystem
        url_for([:edit, @item])
      when VirtualMachine, Service
        url_for([environment, @item])
      else
        url_for([:edit, environment, @item])
      end
    end

    def destroy_url
      case @item
      when Environment
        url_for(environment)
      else
        url_for([environment, @item])
      end
    end
end
