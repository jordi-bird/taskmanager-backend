# frozen_string_literal: true

class TaskManagerSchema < GraphQL::Schema
  mutation(Types::MutationType)
  query(Types::QueryType)

  # 1. Configuració del sistema d'errors
  use GraphQL::Schema::Timeout, max_seconds: 10

  # 2. Handlers d'errors globals
  rescue_from(ActiveRecord::RecordNotFound) do |err, _obj, _args, _ctx, _field|
    raise GraphQL::ExecutionError.new(
      "#{err.model} no trobat",
      extensions: { code: "NOT_FOUND", status: 404 }
    )
  end

  rescue_from(Mutations::BaseMutation::UnauthorizedError) do |err, _obj, _args, _ctx, _field|
    raise GraphQL::ExecutionError.new(
      err.message,
      extensions: { code: "UNAUTHORIZED", status: 401 }
    )
  end

  rescue_from(ActiveRecord::RecordInvalid) do |err, _obj, _args, _ctx, _field|
    raise GraphQL::ExecutionError.new(
      "Validació fallida",
      extensions: {
        code: "VALIDATION_FAILED",
        status: 422,
        errors: err.record.errors.full_messages
      }
    )
  end

  # 3. Configuració existent (Dataloader i identificació d'objectes)
  use GraphQL::Dataloader

  def self.type_error(err, context)
    if err.is_a?(GraphQL::InvalidNullError)
      Sentry.capture_exception(err) if defined?(Sentry)
      nil
    else
      super
    end
  end

  def self.resolve_type(abstract_type, obj, ctx)
    "Types::#{obj.class.name}Type".constantize
  rescue NameError
    raise(GraphQL::RequiredImplementationMissingError, "No es pot trobar el tipus per a #{obj.class.name}")
  end

  max_query_string_tokens(5000)
  validate_max_errors(100)

  # 4. Identificació d'objectes (compatibilitat Relay)
  def self.id_from_object(object, type_definition, query_ctx)
    object.to_gid.to_s
  end

  def self.object_from_id(global_id, query_ctx)
    GlobalID.find(global_id)
  rescue => e
    raise GraphQL::ExecutionError.new(
      "ID invàlid",
      extensions: { code: "INVALID_ID", status: 400 }
    )
  end

  # 5. Mètodes addicionals per a logging
  def self.unauthorized_field(error)
    Sentry.capture_exception(error) if defined?(Sentry)
    super
  end
end