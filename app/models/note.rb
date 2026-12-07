class Note < ApplicationRecord
  belongs_to :user
  belongs_to :source_note, class_name: "Note", optional: true
  has_many :copies, class_name: "Note", foreign_key: "source_note_id", dependent: :nullify

  # Связи для соавторов (многие-ко-многим)
  has_many :note_collaborators, dependent: :destroy
  has_many :collaborators, through: :note_collaborators, source: :user

  # Прикрепленные файлы
  has_many_attached :files

  before_create :generate_share_token

  validates :title, presence: true, length: { maximum: 100 }
  validates :body, presence: true
  validates :tag, inclusion: { in: %w[Личное Проект Идеи], allow_blank: true }

  scope :recent, -> { order(created_at: :desc) }

  # Заметки, доступные пользователю (свои + где он соавтор)
  scope :available_to, ->(user) {
    left_joins(:note_collaborators)
      .where("notes.user_id = :user_id OR note_collaborators.user_id = :user_id", user_id: user.id)
      .distinct
  }

  def shared?
    share_token.present?
  end

  def share!
    update!(share_token: SecureRandom.urlsafe_base64(12)) unless shared?
  end

  def revoke_share!
    update!(share_token: nil)
  end

  def add_collaborator(user)
    collaborators << user unless collaborators.include?(user) || user == self.user
  end

  def can_be_edited_by?(user)
    return true if user == self.user
    return true if shared_editing?
    collaborators.include?(user)
  end

  private

  def generate_share_token
    self.share_token ||= SecureRandom.urlsafe_base64(12)
  end
end
