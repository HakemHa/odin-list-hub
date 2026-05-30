class PostsController < ApplicationController
  def create
    @new_post = current_user.posts.build(
      title: post_params[:title],
      content: post_params[:text]
    )
    if @new_post.save
      List.find(post_params[:list_id]).child_posts << @new_post
      render json: {}, status: :created
    else
      render json: { errors: @new_post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if Post.find(params[:id]).update(title: post_params[:title], content: post_params[:text])
      render json: {}, status: :ok
    else
      render json: { errors: Post.find(params[:id]).errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def post_params
    params.require(:post).permit(:title, :text, :list_id)
  end
end
