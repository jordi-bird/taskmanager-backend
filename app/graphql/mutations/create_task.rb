module Mutations
  class CreateTask < BaseMutation
    argument :title, String, required: true
    argument :description, String, required: false
    argument :status, String, required: false, default_value: 'pending'
    argument :completion_date, GraphQL::Types::ISO8601Date, required: false

    field :success, Boolean, null: false 
    field :task, Types::TaskType, null: true
    field :errors, [String], null: false

    def resolve(title:, description: nil, status: "pending", completion_date: nil)
      authenticate_user!
      user = context[:current_user]
      task = user.tasks.new(title: title, description: description, status: status, completion_date: completion_date)

      if task.save
        { success: true, task: task, errors: [] }
      else
        { success: false, task: nil, errors: task.errors.full_messages }
      end
    end
  end
end