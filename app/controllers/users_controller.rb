class UsersController < ApplicationController
  include Authentication
  skip_before_action :verify_authenticity_token
  
  # GET /users/profile
  def profile
    render json: {
      id: current_user.id,
      name: current_user.name,
      email: current_user.email,
      created_at: current_user.created_at
    }, status: :ok
  end
  
  # PUT /users/profile
  def update
    if current_user.update(user_update_params)
      render json: {
        message: 'Profile updated successfully',
        user: {
          id: current_user.id,
          name: current_user.name,
          email: current_user.email
        }
      }, status: :ok
    else
      render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end
  
  private
  
  def user_update_params
    params.permit(:name, :email, :password, :password_confirmation)
  end
end