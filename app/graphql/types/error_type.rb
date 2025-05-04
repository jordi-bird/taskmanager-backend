module Types
    class ErrorType < Types::BaseObject
      field :field, String, null: true,
            description: "Camp amb error"
      field :messages, [String], null: false,
            description: "Missatges d'error"
      field :type, String, null: true,
            description: "Tipus d'error (Validation, Auth, etc)"
    end
end