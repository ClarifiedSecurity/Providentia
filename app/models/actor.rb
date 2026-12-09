# frozen_string_literal: true

class Actor < ApplicationRecord
  ALLOWED_COLORS = %w(slate amber emerald rose sky orange violet).freeze

  extend FriendlyId
  friendly_id :name, use: [:slugged, :scoped], scope: :environment

  has_ancestry root: :virtual

  attribute :default_visibility, :integer # rails bug during migrations
  enum :default_visibility, { public: 1, actor_only: 2  }, prefix: :default_visibility

  belongs_to :environment, touch: true

  has_many :networks
  has_many :virtual_machines
  has_many :actor_number_configs
  has_many :numbered_virtual_machines, class_name: 'VirtualMachine', as: :numbered_by
  has_many :role_bindings
  has_and_belongs_to_many :capabilities

  scope :numbered, -> {
    where.not(number: nil)
  }

  validates :number, numericality: { only_integer: true, greater_than: 0, allow_blank: true }

  before_save :set_environment_from_parent

  def self.to_icon
    'fa-building-shield'
  end


  def initials
    name.split(' ').map(&:first).map(&:upcase).join
  end

  def all_numbers
    return if !number?
    1.upto(number).to_a
  end

  def ui_color = root.prefs['ui_color'] || 'gray'
  def ui_color=(value)
    return if !ALLOWED_COLORS.include?(value)
    prefs['ui_color'] = value
  end

  def destroyable?
    networks.empty? &&
      virtual_machines.empty? &&
      numbered_virtual_machines.empty?
  end

  private
    def set_environment_from_parent
      return if environment_id && !parent
      parent.environment_id
    end
end
