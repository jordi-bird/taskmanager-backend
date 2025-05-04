module Types
  class QueryType < Types::BaseObject
    field :node, Types::NodeType, null: true, description: "Fetches an object given its ID." do
      argument :id, ID, required: true, description: "ID of the object."
    end

    def node(id:)
      context.schema.object_from_id(id, context)
    end

    field :nodes, [Types::NodeType, null: true], null: true, description: "Fetches a list of objects given a list of IDs." do
      argument :ids, [ID], required: true, description: "IDs of the objects."
    end

    def nodes(ids:)
      ids.map { |id| context.schema.object_from_id(id, context) }
    end

    # Add root-level fields here.
    # They will be entry points for queries on your schema.

    field :tasks, [Types::TaskType], null: false,
      description: "Returns a list of tasks"

    field :task, Types::TaskType, null: true,
      description: "Returns a single task" do
      argument :id, ID, required: true
    end
    field :user_tasks, [Types::TaskType], null: false


    field :users, [Types::UserType], null: false,
      description: "Returns a list of users"

    field :user, Types::UserType, null: true,
      description: "Returns a single user" do
      argument :id, ID, required: true
    end

    def tasks
      Task.all
    end

    def user_tasks
      raise UnauthorizedError unless context[:current_user]
      Task.where(user_id: context[:current_user].id)
    end    

    def task(id:)
      Task.find(id)
    end

    def users
      User.all
    end

    def user(id:)
      User.find(id)
    end
  end
end