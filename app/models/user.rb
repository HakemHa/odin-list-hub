class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :omniauthable, omniauth_providers: [ :google_oauth2 ]

  validates :username, presence: true, uniqueness: true
  validates :username, format: { with: /\A[a-zA-Z0-9_\s().']+\z/ }

  # Mailer
  after_create :send_welcome_email
  after_create :create_root_lists

  # Make log-in via username
  attr_accessor :login
  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    login = conditions.delete(:login)&.downcase
    where(conditions).where(
    [ "lower(username) = :value OR lower(email) = :value", { value: login } ]
    ).first
  end

  # Log-in from google
  def self.from_omniauth(auth)
    if auth.nil?
      return User.new
    end
    user = find_by(email: auth.info.email)
    if user.nil?
      user = where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
        user.email = auth.info.email
        user.password = Devise.friendly_token[0, 20]
        user.username = auth.info.name.presence || "#{auth.info.first_name} #{auth.info.last_name}".strip
        user.username = user.email.split("@").first if user.username.blank?
      end
    end
    user.provider ||= auth.provider
    user.uid ||= auth.uid
    p "THIS IS THE AUTH", auth.info.image
    user.image_url ||= auth.info.image
    user.save!
    user
  end

  # User posts associations
  has_many :posts, foreign_key: :author_id, dependent: :destroy

  # Comments associations
  has_many :post_comments, dependent: :destroy

  # List associations
  has_many :lists, dependent: :destroy

  # Likes associations
  has_many :likes, dependent: :destroy
  has_many :liked_users, through: :likes, source: :element_liked, source_type: "User"
  has_many :liked_lists, through: :likes, source: :element_liked, source_type: "List"
  has_many :liked_posts, through: :likes, source: :element_liked, source_type: "Post"
  has_many :liked_comments, through: :likes, source: :element_liked, source_type: "PostComment"

  # User belonging in lists associations
  has_many :list_elements, as: :element, dependent: :destroy
  has_many :element_of_lists, through: :list_elements, source: :parent

  has_many :received_likes, as: :element_liked, class_name: "Like"
  has_many :users_liking, through: :received_likes, source: :user

  def created_lists
    self.lists.find_by(title: "Created Lists")
  end

  def created_posts
    self.lists.find_by(title: "Created Posts")
  end

  def liked_elements
    self.lists.find_by(title: "Liked Elements")
  end

  private

  def send_welcome_email
    UserMailer.welcome_email(self).deliver_later
  end

  def create_root_lists
    List.create!(
      user_id: self.id,
      title: "Created Lists"
    )
    List.create!(
      user_id: self.id,
      title: "Created Posts"
    )
    List.create!(
      user_id: self.id,
      title: "Liked Elements"
    )
  end
end
