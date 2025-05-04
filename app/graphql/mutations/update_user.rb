  module Mutations
      class UpdateUser < BaseMutation
        argument :id, ID, required: true
        argument :name, String, required: false
        argument :email, String, required: false
        argument :password, String, required: false
        argument :password_confirmation, String, required: false
        argument :avatar, ApolloUploadServer::Upload, required: false 

        field :success, Boolean, null: false
        field :user, Types::UserType, null: true
        field :errors, [String], null: false
    
        def resolve(id:, avatar: nil, **attributes)
          authenticate_user!
          
          user = User.find_by(id: id)
          not_found_error("Usuari") unless user
    
          unless user == current_user
            unauthorized_error("No pots modificar aquest usuari")
          end
    
          if attributes[:password].present? && attributes[:password_confirmation].blank?
            invalid_params_error(["Password confirmation requerida"])
          end
    
          if avatar.present?            
            user.avatar.attach(io: avatar.to_io, filename: avatar.original_filename, content_type: avatar.content_type)
          end

          if user.update(attributes)
            # Convertim la imatge a Base64
            avatar_base64 = user.avatar.attached? ? Base64.encode64(user.avatar.download) : nil
            { success: true, user: user, avatar_base64: avatar_base64, errors: [] }
          else
            { success: false, user: nil, errors: user.errors.full_messages }
          end
        end
      end
    end