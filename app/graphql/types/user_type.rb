module Types
    class UserType < Types::BaseObject
      field :id, ID, null: false
      field :name, String, null: false
      field :email, String, null: false
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
      field :tasks, [Types::TaskType], null: true
      field :avatar_base64, String, null: true 

      # Aquesta funció retorna l'avatar com a cadena base64
      def avatar_base64
        return nil unless object.avatar.attached?

        # Llegeix l'arxiu de l'avatar com a blob i converteix-lo a base64
        base64_data = Base64.encode64(object.avatar.download)
        "data:#{object.avatar.content_type};base64,#{base64_data}"
      end
    end
  end