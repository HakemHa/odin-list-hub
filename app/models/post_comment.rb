class PostComment < ApplicationRecord
  belongs_to :post
  belongs_to :user

  validates :content, presence: true

  has_many :likes, as: :element_liked, dependent: :destroy

  after_create_commit -> {
    broadcast_prepend_to [ self.post, :comments ],
                          target: "post-comments",
                          partial: "users/comment",
                          locals: { comment: self }
  }
end
