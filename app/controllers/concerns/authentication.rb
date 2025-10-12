module Authentication
  extend ActiveSupport::Concern
  
  included do
    before_action :authenticate_request
  end
  
  private
  
  def authenticate_request
    header = request.headers['Authorization']
    
    if header.present?
      token = header.split(' ').last
      begin
        decoded = JsonWebToken.decode(token)
        @current_user = User.find(decoded[:user_id])
      rescue ActiveRecord::RecordNotFound, JWT::DecodeError, JWT::VerificationError, JWT::ExpiredSignature => e
        render json: { error: 'Unauthorized: ' + e.message }, status: :unauthorized
      end
    else
      render json: { error: 'Authorization header missing' }, status: :unauthorized
    end
  end
  
  def current_user
    @current_user
  end
end