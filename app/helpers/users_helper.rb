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
end
