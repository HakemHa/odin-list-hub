class Post < ApplicationRecord
  belongs_to :author, class_name: "User"

  # Ensures content exists
  validates :content, presence: true

  # Post likes associations
  has_many :post_likes, dependent: :destroy
  has_many :users_liking, through: :post_likes, source: :user

  # Post comments associations
  has_many :post_comments, dependent: :destroy

  # Post belonging associations
  has_many :list_elements, as: :element, dependent: :destroy

  # Likes associations
  has_many :likes, as: :element_liked, dependent: :destroy
end
