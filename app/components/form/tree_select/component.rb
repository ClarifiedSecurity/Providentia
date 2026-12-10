# frozen_string_literal: true

class Form::TreeSelect::Component < ApplicationViewComponent
  param :form
  param :field
  param :scope

  private
    def entity_noun = records.first.class.model_name.human.downcase
    def records = @records ||= OrderedTree.result_for(scope)
    def selected = @selected ||= form.object.public_send(field)
    def field_name = "#{field}_id"
end
