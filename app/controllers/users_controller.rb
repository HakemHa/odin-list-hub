class UsersController < ApplicationController
  before_action :authenticate_user!
  def index
    @user = current_user
    @liked_pagy, liked_content_links = pagy(@user.liked_elements.list_elements, page_param: :liked_page)
    @liked_content = liked_content_links.map(&:element)
    total_count = ActiveRecord::Base.connection.select_value(<<-SQL)
    SELECT  (SELECT COUNT(*) FROM posts) +
            (SELECT COUNT(*) FROM users) +
            (SELECT COUNT(*) FROM lists)
    SQL
    limit = 20
    page = params[:recent_page].to_i > 0 ? params[:recent_page].to_i : 1
    offset = ActiveRecord::Base.sanitize_sql((page - 1) * limit)
    sql = <<-SQL
      (SELECT id, 'Post' AS record_type, updated_at FROM posts)
      UNION
      (SELECT id, 'User' AS record_type, updated_at FROM users)
      UNION
      (SELECT id, 'List' AS record_type, updated_at FROM lists)
      ORDER BY updated_at DESC
      LIMIT #{limit} OFFSET #{offset}
    SQL
    identifiers = ActiveRecord::Base.connection.select_all(sql).to_a
    @recent_content = parse_polymorphic_records(identifiers)
    @recent_pagy = Pagy.new(count: total_count, limit: limit, page: page, page_param: :recent_page)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def my_lists
    @user = current_user
    @pagy, @lists = pagy(current_user.lists)
    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def user
    @user = current_user
    @guest_user = User.find(params[:id].to_i)
    @pagy, @lists = pagy(@guest_user.lists)
    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def list
    @user = current_user
    @list = List.find(params[:id].to_i)
    @pagy, list_identifiers = pagy(@list.list_elements)
    @list_elements = list_identifiers.map(&:element)
    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def post
    @user = current_user
    @post = Post.find(params[:id].to_i)
    @pagy, @comments = pagy(@post.post_comments.order(created_at: :desc))
    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def search
    @query = params[:query]
    @type = params[:context_type] || detect_type_from_referrer
    @id = params[:context_id] || detect_id_from_referrer
    respond_to do |format|
      format.turbo_stream do
        case @type
        when "list"
          @list = List.find(@id)
          scope = search_list_elements(@list, @query)
          @pagy, @results = pagy(scope, items: 20)
          @results = @results.map(&:element)
          @first_load = @pagy.page == 1
          render "search_list"
        when "post"
          @post = Post.find(@id)
          scope = search_post_comments(@post, @query)
          @pagy, @results = pagy(scope, items: 20)
          @first_load = @pagy.page == 1
          render "search_post"
        else
          recent_count = count_recent_results(@query)
          @recent_pagy = Pagy.new(count: recent_count, items: 20, page: params[:recent_page] || 1, page_param: :recent_page)
          @recent_results = get_recent_results(@query, @recent_pagy.limit, @recent_pagy.offset)
          liked_scope = get_liked_results(current_user, @query)
          @liked_pagy, @liked_results = pagy(liked_scope, page_param: :liked_page, items: 20)
          @liked_results = @liked_results.map(&:element)
          @first_load = (params[:recent_page].blank? || params[:recent_page] == "1") && (params[:liked_page].blank? || params[:liked_page] == "1")
          render "search_index"
        end
      end
    end
  end

  private

  def parse_polymorphic_records(identifiers)
    return [] if identifiers.empty?

    batches = identifiers.group_by { |r| r["record_type"] }
    records = {}
    batches.each do |type, rows|
      ids = rows.map { |r| r["id"] }
      records[type] = type.constantize.where(id: ids).index_by(&:id)
    end

    identifiers.map do |r|
      records[r["record_type"]][r["id"]]
    end
  end

  def search_list_elements(list, query = nil)
    elements = list.list_elements
    return elements if query.blank?
    term = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
    elements.left_outer_joins(:list).left_outer_joins(:post).left_outer_joins(:user).where("posts.title ILIKE ? OR users.username ILIKE ? OR lists.title ILIKE ?", term, term, term)
  end

  def search_post_comments(post, query = nil)
    return post.post_comments.order(created_at: :desc) if query.blank?
    post.post_comments.where("content ILIKE ?", "%#{ActiveRecord::Base.sanitize_sql_like(query)}%")
  end

  def get_recent_results(query = nil, limit = 20, offset = 0)
    filter_sql = query.present? ? "WHERE title ILIKE '%#{ActiveRecord::Base.sanitize_sql_like(query)}%'" : ""
    sql = <<-SQL
      SELECT id, record_type FROM (
        (SELECT id, 'Post' as record_type, updated_at, title FROM posts)
        UNION ALL
        (SELECT id, 'List' as record_type, updated_at, title FROM lists)
        UNION ALL
        (SELECT id, 'User' as record_type, updated_at, username AS title FROM users)
      ) AS combined
      #{filter_sql}
      ORDER BY updated_at DESC
      LIMIT #{limit} OFFSET #{offset}
    SQL
    identifiers = ActiveRecord::Base.connection.select_all(sql).to_a
    parse_polymorphic_records(identifiers)
  end

  def count_recent_results(query = nil)
    filter_sql = query.present? ? "WHERE title ILIKE '%#{ActiveRecord::Base.sanitize_sql_like(query)}%'" : ""
    sql = "SELECT COUNT (*) FROM ((SELECT title FROM posts) UNION ALL (SELECT title FROM lists) UNION ALL (SELECT username FROM users)) as c #{filter_sql}"
    ActiveRecord::Base.connection.select_value(sql)
  end

  def get_liked_results(user, query = nil)
    liked_elements = user.liked_elements.list_elements
    return liked_elements if query.blank?
    term = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
    liked_elements.left_outer_joins(:list, :post, :user).where("posts.title ILIKE ? OR users.username ILIKE ? OR lists.title ILIKE ?", term, term, term)
  end

  def detect_type_from_referrer
    path = URI.parse(request.referrer || "").path
    return "list" if path.include?("/list")
    return "post" if path.include?("/post")
    "index"
  end

  def detect_id_from_referrer
    Rack::Utils.parse_nested_query(URI.parse(request.referrer || "").query)["id"]
  end
end
