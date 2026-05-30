class CommentsController < ApplicationController
  def create
    @new_comment = current_user.post_comments.build(
      content: comment_params[:comment],
      post_id: comment_params[:post_id]
    )
    p "New comment", @new_comment
    if @new_comment.save
      render json: {}, status: :created
    else
      render json: { errors: @new_comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:comment, :post_id)
  end
end
