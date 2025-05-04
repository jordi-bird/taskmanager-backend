module Mutations
  class DeleteUser < BaseMutation
    argument :id, ID, required: true

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve(id:)
      authenticate_user!

      user = User.find_by(id: id)
      not_found_error("Usuari") unless user

      unless user == current_user
        unauthorized_error("No pots eliminar aquest usuari")
      end

      if user.destroy
        { success: true, errors: [] }
      else
        { success: false, errors: user.errors.full_messages }
      end
    end
  end
end