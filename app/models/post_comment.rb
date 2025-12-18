class PostComment < ApplicationRecord
  belongs_to :post
  belongs_to :user

  validates :content, presence: true

  has_many :likes, as: :element_liked, dependent: :destroy
end
