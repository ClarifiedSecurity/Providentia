# frozen_string_literal: true

class OrderedTree < Patterns::Calculation
  private
    def result = traverse(subtree: query.arrange)

    def traverse(result_set: [], subtree:)
      Naturally.sort(subtree.keys, by: :downcased_name).each do |key|
        result_set << key
        traverse(result_set:, subtree: subtree[key])
      end
      result_set
    end

    def query = subject
      .select("#{subject.table_name}.*", "lower(#{subject.table_name}.name) as downcased_name")
end
