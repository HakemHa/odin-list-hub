class UserLike < ApplicationRecord
  belongs_to :liking, class_name: "User"
  belongs_to :liked, class_name: "User"

  validates :liking_id, uniqueness: { scope: :liked_id }
  validate :cannot_like_self

  private

  def cannot_like_self
    errors.add(:liked, "cannot like yourself") if liking_id == liked_id
  end
end
