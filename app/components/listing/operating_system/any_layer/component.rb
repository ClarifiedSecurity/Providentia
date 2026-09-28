# frozen_string_literal: true

class Listing::OperatingSystem::AnyLayer::Component < ApplicationViewComponent
  param :passed_subtree
  option :override_depth, optional: true, default: -> { nil }

  private
    def new_override_depth = (override_depth + 1 if override_depth)
end
