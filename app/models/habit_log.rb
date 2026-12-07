class HabitLog < ApplicationRecord
  belongs_to :habit

  # Защита от дублей (одна привычка не может быть выполнена дважды в один день)
  validates :completed_on, uniqueness: { scope: :habit_id }
end
