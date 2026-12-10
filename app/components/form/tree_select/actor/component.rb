# frozen_string_literal: true

class Form::TreeSelect::Actor::Component < Form::TreeSelect::Component
  private
    def row_selectable?(_record) = true
    def trigger_display(record) = tag.span(class: 'shrink-0') { render Chip::Actor::Component.new(record) }

    def row_content(record)
      safe_join([
        tag.span(data: { chip_template: '' }, class: 'hidden') do
          render Chip::Actor::Component.new(record)
        end,
        tag.span(class: 'w-24 shrink-0') do
          render Chip::Actor::Component.new(record, text: record.abbreviation)
        end,
        tag.span(record.name, class: 'truncate'),
      ])
    end
end
