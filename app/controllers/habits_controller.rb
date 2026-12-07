class HabitsController < ApplicationController
  before_action :require_login
  before_action :set_habit, only: [ :destroy, :edit, :update ]

  def index
    @habits = current_user.habits.order(created_at: :desc)
  end

  def new
    @habit = Habit.new
  end

  def create
    @habit = current_user.habits.build(habit_params)

    # Сохраняем дни
    if params[:habit][:days].present?
      @habit.days = params[:habit][:days].reject(&:blank?).join(",")
    end

    if @habit.save
      redirect_to root_path, notice: "Привычка создана! Дни: #{@habit.days}"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # Обновляем текстовые поля
    @habit.assign_attributes(habit_params)

    # Сохраняем дни
    if params[:habit][:days].present?
      @habit.days = params[:habit][:days].reject(&:blank?).join(",")
    end

    if @habit.save
      redirect_to habits_path, notice: "Привычка обновлена! Дни: #{@habit.days}"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @habit.destroy
    redirect_back fallback_location: root_path, notice: "Привычка удалена!"
  end

  private

  def set_habit
    @habit = current_user.habits.find(params[:id])
  end

  def habit_params
    params.require(:habit).permit(:name, :description, :frequency)
  end
end
