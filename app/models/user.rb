class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  validates :username, presence: true, uniqueness: true
  validates :username, format: { with: /\A[a-zA-Z0-9_]+\z/ }

  # Make log-in via username
  attr_accessor :login
  def self.find_for_database_authentication(warden_condition)
    conditions = warden_conditions.dup
    login = conditions.delete(:login)&.downcase
    where(conditions).where(
    [ "lower(username) = :value OR lower(email) = :value", { value: login } ]
    ).first
  end

  # User likes associations
  has_many :given_likes, class_name: "UserLike", foreign_key: :liking_id, dependent: :destroy
  has_many :liked_users, through: :given_likes, source: :liked

  has_many :received_likes, class_name: "UserLike", foreign_key: :liked_id, dependent: :destroy
  has_many :liking_users, through: :received_likes, source: :liking

  # User posts associations
  has_many :posts, foreign_key: :author_id, dependent: :destroy

  # Post likes association
  has_many :post_likes, dependent: :destroy
  has_many :liked_posts, through: :post_likes, source: :post

  # Comments associations
  has_many :post_comments, dependent: :destroy

  # List associations
  has_many :lists, dependent: :destroy

  # Likes associations
  has_many :likes, dependent: :destroy
  has_many :liked_users, through: :likes, source: :element_liked, source_type: "User"
  has_many :liked_lists, through: :likes, source: :element_liked, source_type: "List"
  has_many :liked_posts, through: :likes, source: :element_liked, source_type: "Post"
  has_many :liked_commenta, through: :likes, source: :element_liked, source_type: "PostComment"

  has_many :received_likes, as: :element_liked, class_name: "Like"
  has_many :users_liking, through: :received_likes, source: :user
end
