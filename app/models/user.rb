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
end
