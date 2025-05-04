class User < ApplicationRecord
    has_secure_password
    has_one_attached :avatar
    
    validates :email, presence: true, uniqueness: true
    validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
    
    has_many :tasks, dependent: :destroy
  end