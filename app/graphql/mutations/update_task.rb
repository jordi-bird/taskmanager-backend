module Mutations
  class UpdateTask < BaseMutation
    argument :id, ID, required: true
    argument :title, String, required: false
    argument :description, String, required: false
    argument :status, String, required: false
    argument :completion_date, GraphQL::Types::ISO8601Date, required: false

    field :success, Boolean, null: false 
    field :task, Types::TaskType, null: true
    field :errors, [String], null: false

    def resolve(id:, title:, description:, status:, completion_date:)
      authenticate_user!
      
      task = context[:current_user].tasks.find_by(id: id)
      not_found_error("Tasca") unless task

      if task.update(title: title, description: description, status: status, completion_date: completion_date)
        { success: true, task: task, errors: [] }
      else
        { success: false, task: nil, errors: task.errors.full_messages }
      end
    end
  end
end