# frozen_string_literal: true

class Form::OsTreeSelect::Component < ApplicationViewComponent
  param :form
  param :field
  param :operating_systems_scope

  private
    def operating_systems = @operating_systems ||= OrderedTree.result_for(operating_systems_scope)
    def selected = @selected ||= form.object.public_send(field)
    def field_name = "#{field}_id"
end
