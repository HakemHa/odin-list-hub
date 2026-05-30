class ListsController < ApplicationController
  def create
    @new_list = current_user.lists.build(
      title: list_params[:title]
    )
    if @new_list.save
      List.find(list_params[:parent_id]).child_lists << @new_list
      render json: { url: view_list_path(id: @new_list.id) }, status: :created
    else
      render json: { errors: @new_list.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def hierarchy
    list = List.find(params[:id])
    if list.root?
      list = current_user.created_lists
    end
    render json: {
      current: list,
      children: list.child_lists
    }
  end

  def add_form
    @type = params[:type]
    @parent_list = List.find(params[:parent_id])

    case @type
    when "list"
      @options = current_user.created_lists.child_lists + current_user.liked_lists
    when "post"
      @options = current_user.created_posts.child_posts + current_user.liked_posts
    when "user"
      @options = current_user.liked_users
    end

    respond_to do |format|
      p format
      format.turbo_stream
    end
  end

  def new_content
    @type = params[:type]
    @parent_id = params[:parent_id]
    @record = @type == "list" ? List.new : Post.new
  end

  private

  def list_params
    params.require(:list).permit(:title, :parent_id)
  end
end
