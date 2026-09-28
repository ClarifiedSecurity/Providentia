# frozen_string_literal: true

class Listing::OperatingSystem::Component < ApplicationViewComponent
  param :passed_subtree
  option :override_depth, optional: true, default: -> { nil }

  LAYER_COMPONENTS = {
    0 => Listing::OperatingSystem::RootLayer::Component,
    1 => Listing::OperatingSystem::SecondLayer::Component,
    2 => Listing::OperatingSystem::ThirdLayer::Component
  }.freeze
  DEFAULT_LAYER_COMPONENT = Listing::OperatingSystem::AnyLayer::Component

  def call = render(current_layer_component)

  private
    def render? = passed_subtree.present?

    def current_depth = @current_depth ||= passed_subtree.keys.first.depth
    def current_layer_component = (LAYER_COMPONENTS[override_depth || current_depth] || DEFAULT_LAYER_COMPONENT).new(passed_subtree, override_depth:)
end
