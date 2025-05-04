module Mutations
  class CreateUser < BaseMutation
    argument :name, String, required: true
    argument :email, String, required: true
    argument :password, String, required: true
    argument :password_confirmation, String, required: true

    field :user, Types::UserType, null: true
    field :errors, [String], null: false
    field :token, String, null: true

    def resolve(name:, email:, password:, password_confirmation:)
      if password != password_confirmation
        return {
          user: nil,
          token: nil,
          errors: ["Password and password confirmation do not match"]
        }
      end

      existing_user = User.find_by(email: email)
      if existing_user
        return {
          user: nil,
          token: nil,
          errors: ["Email has already been taken"]
        }
      end

      user = User.new(
        name: name,
        email: email,
        password: password,
        password_confirmation: password_confirmation
      )

      if user.save
        {
          user: user,
          token: generate_token(user),
          errors: []
        }
      else
        {
          user: nil,
          token: nil,
          errors: user.errors.full_messages
        }
      end
    end
  end
end
