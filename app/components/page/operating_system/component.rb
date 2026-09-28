# frozen_string_literal: true

class Page::OperatingSystem::Component < ApplicationViewComponent
  param :operating_system

  private
    def children = operating_system.children.order(:name).map { it.subtree.arrange(order: :name) }
end
