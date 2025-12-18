class Like < ApplicationRecord
  belongs_to :user
  belongs_to :element_liked, polymorphic: true

  validates :user_id, presence: true
  validates :element_liked_id, presence: true
  validates :element_liked_type, presence: true
end
