# frozen_string_literal: true

class GraphqlController < ApplicationController
  # If accessing from outside this domain, nullify the session
  # This allows for outside API access while preventing CSRF attacks,
  # but you'll have to authenticate your user separately
  # protect_from_forgery with: :null_session

  def execute
    variables = prepare_variables(params[:variables])
    query = params[:query]
    operation_name = params[:operationName]
    context = {
      # Query context goes here, for example:
      # current_user: current_user,
      current_user: authenticate_user,
    }
    result = TaskManagerSchema.execute(query, variables: variables, context: context, operation_name: operation_name)
    render json: result
  rescue StandardError => e
    raise e unless Rails.env.development?
    handle_error_in_development(e)
  end

  private

  # Handle variables in form data, JSON body, or a blank value
  def prepare_variables(variables_param)
    case variables_param
    when String
      if variables_param.present?
        JSON.parse(variables_param) || {}
      else
        {}
      end
    when Hash
      variables_param
    when ActionController::Parameters
      variables_param.to_unsafe_hash # GraphQL-Ruby will validate name and type of incoming variables.
    when nil
      {}
    else
      raise ArgumentError, "Unexpected parameter: #{variables_param}"
    end
  end

  def handle_error_in_development(e)
    logger.error e.message
    logger.error e.backtrace.join("\n")

    render json: { errors: [{ message: e.message, backtrace: e.backtrace }], data: {} }, status: 500
  end
  
  #Afegit per autenticar l'usuari
  def authenticate_user
    header = request.headers['Authorization']
    return nil unless header&.start_with?('Bearer ')
  
    token = header.split(' ').last
    begin
      payload = JWT.decode(token, Rails.application.credentials.secret_key_base).first
      User.find(payload['user_id'])
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      nil
    end
  end

  def context
    {
      current_user: current_user
    }
  end
  # This method is used to find the current user based on the JWT token
  # in the Authorization header. It decodes the token and retrieves the user ID.
  # If the token is invalid or the user is not found, it returns nil.
  def current_user
    return nil unless request.headers['Authorization'].present?
  
    token = request.headers['Authorization'].split(' ').last
    decoded = JsonWebToken.decode(token)
    User.find_by(id: decoded[:user_id])
  rescue
    nil
  end
end
