class Post < ApplicationRecord
  belongs_to :author, class_name: "User"

  validates :content, presence: true

  has_many :post_likes, dependent: :destroy
  has_many :users_liking, through: :post_likes, source: :user

  has_many :post_comments, dependent: :destroy
end
