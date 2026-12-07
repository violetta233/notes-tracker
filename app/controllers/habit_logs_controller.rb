class HabitLogsController < ApplicationController
  before_action :require_login

  def create
    @habit = current_user.habits.find(params[:habit_id])
    date = Date.current

    # Если уже выполнена сегодня — удаляем отметку (отмена)
    # Если нет — создаем
    log = @habit.habit_logs.find_by(completed_on: date)

    if log
      log.destroy
      notice = "Отметка снята"
    else
      @habit.habit_logs.create!(completed_on: date)
      notice = "Привычка выполнена! Так держать!"
    end

    redirect_back fallback_location: root_path, notice: notice
  end
end
