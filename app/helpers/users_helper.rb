module UsersHelper
  def user_avatar(user, size = 80)
    if user.image_url.present?
      image_tag user.image_url, alt: user.email, size: "#{size}x#{size}"
    else
      gravatar_id = Digest::MD5.hexdigest(user.email.downcase)
      gravatar_url = "https://secure.gravatar.com/avatar/#{gravatar_id}?s=#{size}&d=identicon"
      image_tag gravatar_url, alt: user.email
    end
  end

  def render_post_markup(content)
    p "Running..."
    # 1. Turn content into html safe.
    text = h(content)

    # 2. Deal with any 'real' backlashes
    text.gsub(/\\\\/, "&#92;")

    # 3. Define the formats supported
    formats = [
      [ [ "\\*" ], [ "<strong>", "</strong>" ] ],
      [ [ "_" ], [ "<em>", "</em>" ] ],
      [ [ "~" ], [ "<s>", "</s>" ] ],
      [ [ "`" ], [ "<code>", "</code>" ] ],
      [ [ "^&gt;", "(\n|$)" ], [ "<blockquote>", "</blockquote>" ] ],
      [ [ "&lt;img", "/&gt;" ], [ "<img", "/>" ] ]
    ]

    # 4. Go over the formats and substitute for tags
    formats.each do |search, transform|
      start_search, end_search = search[0 % search.length], search[1 % search.length]
      captureRegex = /(?<!\\)#{start_search}(.*?)(?<!\\)#{end_search}/
      text.gsub!(captureRegex) do
        inner_content = $1
        wrap_tag(transform, inner_content)
      end
      text.gsub!(/\\(#{start_search}|#{end_search})/, '\1')
    end

    # 5. Remove escape backlashes
    text.html_safe
  end

  private

  def wrap_tag(transform, inner_content)
    transform[0 % transform.length] + inner_content + transform[1 % transform.length]
  end
end
