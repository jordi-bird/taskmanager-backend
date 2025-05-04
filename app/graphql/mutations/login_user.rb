module Mutations
  class LoginUser < BaseMutation
    argument :email, String, required: true
    argument :password, String, required: true

    field :token, String, null: true
    field :user, Types::UserType, null: true
    field :errors, [String], null: false

    def resolve(email:, password:)
      user = User.find_by(email: email.downcase)

      if user&.authenticate(password)
        token = generate_token(user)
        { user: user, token: token, errors: [] }
      else
        invalid_params_error(["Email o contrasenya incorrectes"])
      end
    end

    private

    def generate_token(user)
      payload = { user_id: user.id, exp: 24.hours.from_now.to_i }
      JWT.encode(payload, Rails.application.credentials.secret_key_base)
    end
  end
end