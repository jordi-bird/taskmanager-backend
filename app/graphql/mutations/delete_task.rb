module Mutations
  class DeleteTask < BaseMutation
    argument :id, ID, required: true

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve(id:)
      authenticate_user!
      
      task = context[:current_user].tasks.find_by(id: id)
      not_found_error("Tasca") unless task

      if task.destroy
        { success: true, errors: [] }
      else
        { success: false, errors: task.errors.full_messages }
      end
    end
  end
end
