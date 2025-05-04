1. Creació project rails amb postgreSQL
rails new task_manager --database=postgresql --webpack=react --skip-test

2. Configuració DB (config/database.yml)
default: &default
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  username: postgres
  password: password
  host: localhost

development:
  <<: *default
  database: task_manager_development

test:
  <<: *default
  database: task_manager_test

3. Creació DB
rails db:create

4. Afegir GraphQL
bundle add graphql --> Afegeix al gem file
rails generate graphql:install --> Genera fitxers graphql

5. Creació Models
rails generate model User name:string email:string:uniq password_digest:string
rails generate model Task title:string description:text status:string user:references

6. Exemples Models

class User < ApplicationRecord
  has_secure_password
  validates :email, presence: true, uniqueness: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
  
  has_many :tasks, dependent: :destroy
end

class Task < ApplicationRecord
  belongs_to :user
  
  validates :title, presence: true
  validates :status, inclusion: { in: %w[pending in_progress completed] }
  
  enum status: {
    pending: 'pending',
    in_progress: 'in_progress',
    completed: 'completed'
  }, _default: 'pending'
end

7. Un cop definits els models fem migration per crear-los a DB

rails db:migrate

8. GraphQL

    8.1. Crear tipus:
        · ex1: app/graphql/types/user_type.rb
            module Types
                class UserType < Types::BaseObject
                    field :id, ID, null: false
                    field :name, String, null: false
                    field :email, String, null: false
                    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
                    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
                    field :tasks, [Types::TaskType], null: true
                end
            end
                
        · ex2: app/graphql/types/task_type.rb
            module Types
                class TaskType < Types::BaseObject
                    field :id, ID, null: false
                    field :title, String, null: false
                    field :description, String, null: true
                    field :status, String, null: false
                    field :user, Types::UserType, null: false
                    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
                    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
                end
            end

    8.2. Mutations:
        · app/graphql/mutations/create_user.rb
            module Mutations
                class CreateUser < BaseMutation
                    argument :name, String, required: true
                    argument :email, String, required: true
                    argument :password, String, required: true
                    argument :password_confirmation, String, required: true

                    field :user, Types::UserType, null: true
                    field :errors, [String], null: false

                    def resolve(name:, email:, password:, password_confirmation:)
                    user = User.new(
                        name: name,
                        email: email,
                        password: password,
                        password_confirmation: password_confirmation
                    )

                    if user.save
                        { user: user, errors: [] }
                    else
                        { user: nil, errors: user.errors.full_messages }
                    end
                    end
                end
            end



        · app/graphql/mutations/create_task.rb
            module Mutations
                class CreateTask < BaseMutation
                    argument :title, String, required: true
                    argument :description, String, required: false
                    argument :status, String, required: false

                    field :task, Types::TaskType, null: true
                    field :errors, [String], null: false

                    def resolve(title:, description: nil, status: 'pending')
                    # Temporarily create task without user, we'll add auth later
                    task = Task.new(
                        title: title,
                        description: description,
                        status: status
                    )

                    if task.save
                        { task: task, errors: [] }
                    else
                        { task: nil, errors: task.errors.full_messages }
                    end
                    end
                end
            end

        · app/graphql/types/mutation_type.rb
            module Types
                class MutationType < Types::BaseObject
                    field :create_user, mutation: Mutations::CreateUser
                    field :create_task, mutation: Mutations::CreateTask
                end
            end


    8.3. Queries
        · app/graphql/types/query_type.rb:
            module Types
                class QueryType < Types::BaseObject
                    # Add root-level fields here.
                    # They will be entry points for queries on your schema.

                    field :tasks, [Types::TaskType], null: false,
                    description: "Returns a list of tasks"

                    field :task, Types::TaskType, null: true,
                    description: "Returns a single task" do
                    argument :id, ID, required: true
                    end

                    field :users, [Types::UserType], null: false,
                    description: "Returns a list of users"

                    field :user, Types::UserType, null: true,
                    description: "Returns a single user" do
                    argument :id, ID, required: true
                    end

                    def tasks
                    Task.all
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


