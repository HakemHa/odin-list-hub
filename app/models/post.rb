class Post < ApplicationRecord
  belongs_to :author, class_name: "User"

  after_create :add_to_root_list

  # Ensures title exists
  validates :title, presence: true
  validates :content, presence: true

  # Post likes associations
  has_many :post_likes, dependent: :destroy
  has_many :users_liking, through: :post_likes, source: :user

  # Post comments associations
  has_many :post_comments, dependent: :destroy

  # Post belonging associations
  has_many :list_elements, as: :element, dependent: :destroy
  has_many :element_of_lists, through: :list_elements, source: :parent

  # Likes associations
  has_many :likes, as: :element_liked, dependent: :destroy

  after_update_commit -> {
    broadcast_replace_to  [ self, :content ],
                          target: "post-content",
                          partial: "users/post_content",
                          locals: { post: self, user: self.author }
  }, on: :update

  private

  def add_to_root_list
    if !self.author.created_posts.list_elements.where(element: self)
      self.author.created_posts.list_elements.create!(
        element: self,
        system_operation: true
      )
    end
  end
end
