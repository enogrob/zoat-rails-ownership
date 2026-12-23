class Api::V1::BaseController < ActionController::API
  before_action :authenticate_user
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  private

  attr_reader :current_user

  def authenticate_user
    token = request.authorization.to_s[/\ABearer ([0-9a-f]{64})\z/, 1]
    @current_user = User.authenticate_token(token)
    render json: { error: "unauthorized" }, status: :unauthorized unless @current_user
  end

  def not_found
    render json: { error: "not_found" }, status: :not_found
  end
end
