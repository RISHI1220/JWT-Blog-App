class PostsController < ApplicationController
  include Authentication
  skip_before_action :verify_authenticity_token
  before_action :set_post, only: [:show, :update, :destroy]
  
  # GET /posts
  def index
    posts = Post.includes(:user).all
    render json: posts.map { |post| post_json(post) }, status: :ok
  end
  
  # GET /posts/:id
  def show
    render json: post_json(@post), status: :ok
  end
  
  # POST /posts
  def create
    post = current_user.posts.build(post_params)
    
    if post.save
      render json: {
        message: 'Post created successfully',
        post: post_json(post)
      }, status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_entity
    end
  end
  
  # PUT /posts/:id
  def update
    if @post.user_id != current_user.id
      return render json: { error: 'You are not authorized to update this post' }, status: :forbidden
    end
    
    if @post.update(post_params)
      render json: {
        message: 'Post updated successfully',
        post: post_json(@post)
      }, status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end
  
  # DELETE /posts/:id
  def destroy
    if @post.user_id != current_user.id
      return render json: { error: 'You are not authorized to delete this post' }, status: :forbidden
    end
    
    @post.destroy
    render json: { message: 'Post deleted successfully' }, status: :ok
  end
  
  # GET /posts/my_posts
  def my_posts
    posts = current_user.posts
    render json: posts.map { |post| post_json(post) }, status: :ok
  end
  
  private
  
  def set_post
    @post = Post.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Post not found' }, status: :not_found
  end
  
  def post_params
    params.permit(:title, :content)
  end
  
  def post_json(post)
    {
      id: post.id,
      title: post.title,
      content: post.content,
      created_at: post.created_at,
      updated_at: post.updated_at,
      author: {
        id: post.user.id,
        name: post.user.name,
        email: post.user.email
      }
    }
  end
end