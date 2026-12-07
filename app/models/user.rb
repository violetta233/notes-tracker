class User < ApplicationRecord
  has_secure_password
  has_many :notes, dependent: :destroy
  has_many :habits, dependent: :destroy

  # связи для соавторства
  has_many :note_collaborators, dependent: :destroy
  has_many :collaborated_notes, through: :note_collaborators, source: :note

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
