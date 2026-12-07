class AddDaysToHabits < ActiveRecord::Migration[8.1]
  def change
    add_column :habits, :days, :string
  end
end
