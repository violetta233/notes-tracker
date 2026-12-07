class Habit < ApplicationRecord
  belongs_to :user
  has_many :habit_logs, dependent: :destroy

  # Проверка: выполнена ли привычка сегодня?
  def completed_today?
    habit_logs.exists?(completed_on: Date.current)
  end

  # Подсчет стрика (дней подряд)
  def current_streak
    streak = 0
    date = Date.current

    # Если сегодня не выполнена, начинаем проверку со вчера
    date = Date.yesterday unless completed_today?

    loop do
      if habit_logs.exists?(completed_on: date)
        streak += 1
        date -= 1.day
      else
        break
      end
    end
    streak
  end

  # Возвращает массив из 7 дней (выполнена/не выполнена) для мини-календаря
  def last_7_days
    (0..6).map do |i|
      date = Date.current - i.days
      {
        date: date,
        completed: habit_logs.exists?(completed_on: date)
      }
    end.reverse
  end

  # Сохраняем дни в виде массива чисел
  def selected_days
    days.present? ? days.split(",").map(&:to_i) : []
  end

  # Проверяем, выбран ли конкретный день
  def selected_day?(day_number)
    selected_days.include?(day_number)
  end

  # Проверяем, запланирована ли привычка на конкретную дату
  def day_selected?(date)
    day_number = date.wday == 0 ? 7 : date.wday
    selected_days.include?(day_number)
  end
end
