# frozen_string_literal: true

class Form::TreeSelect::OperatingSystem::Component < Form::TreeSelect::Component
  private
    def row_selectable?(record) = record.is_childless?

    def trigger_display(record)
      safe_join([icon_tag(record), name_tag(record)])
    end

    def row_content(record)
      tag.span(data: { chip_template: '' }, class: 'grow min-w-0 flex items-center gap-2') do
        safe_join([icon_tag(record), name_tag(record)])
      end
    end

    def icon_tag(record) = tag.i(class: "fa #{record.to_icon} w-5 text-center shrink-0")
    def name_tag(record) = tag.span(record.name, class: 'truncate')
end
