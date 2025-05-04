class AddCompletionDateToTasks < ActiveRecord::Migration[8.0]
  def change
    add_column :tasks, :completion_date, :date
  end
end
