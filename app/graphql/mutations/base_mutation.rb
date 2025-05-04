# frozen_string_literal: true

module Mutations
  class BaseMutation < GraphQL::Schema::Mutation
    null false
    # argument_class Types::BaseArgument
    # field_class Types::BaseField
    # input_object_class Types::BaseInputObject
    # object_class Types::BaseObject

    # Errors comuns
    class UnauthorizedError < StandardError; end
    class NotFoundError < StandardError; end
    class InvalidParamsError < StandardError; end

    protected

    # Mètodes d'error estàndard
    def unauthorized_error(message = "Accés no autoritzat")
      raise UnauthorizedError, message
    end

    def not_found_error(resource = "Recurs")
      raise NotFoundError, "#{resource} no trobat"
    end

    def invalid_params_error(errors = [])
      raise InvalidParamsError, errors.join(", ")
    end

    # Handler global d'errors
    def self.resolve(**args)
      super
    rescue UnauthorizedError, NotFoundError, InvalidParamsError => e
      error_result(e.class.name.demodulize, e.message)
    rescue ActiveRecord::RecordInvalid => e
      error_result("ValidationError", e.record.errors.full_messages)
    rescue StandardError => e
      Rails.logger.error("Mutation Error: #{e.message}")
      error_result("ServerError", "Error intern del servidor")
    end

    private_class_method

    def self.error_result(type, message)
      {
        "#{type.underscore}": [message].flatten,
        success: false
      }
    end

    private
    
    def authenticate_user!
      return if context[:current_user]

      raise GraphQL::ExecutionError.new(
        "No autoritzat",
        extensions: { code: "UNAUTHORIZED" }
      )
    end

    def current_user
      context[:current_user] || raise("Usuari no autenticat")
    end

    def generate_token(user)
      payload = { user_id: user.id, exp: 24.hours.from_now.to_i }
      JWT.encode(payload, Rails.application.credentials.secret_key_base)
    end

  end
end


# module Mutations
#   class BaseMutation < GraphQL::Schema::Mutation
#     null false
#   end
# end

