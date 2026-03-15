class ApplicationController < ActionController::API
  include ActionController::MimeResponds

  def authenticate_api_key!(required_scope: nil)
    token = request.headers["Authorization"]&.split(" ")&.last
    current_api_key = ApiKey.find_by(token: token)

    unless current_api_key
      render json: { error: "Authorization token not recognised" }, status: 401
      return
    end

    if required_scope && !current_api_key.scopes.include?(required_scope)
      render json: { error: "Missing required scope of: #{required_scope}" }, status: :forbidden # 403
      return
    end

    current_api_key
  end
end
