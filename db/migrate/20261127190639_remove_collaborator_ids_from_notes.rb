class RemoveCollaboratorIdsFromNotes < ActiveRecord::Migration[8.1]
  def change
    remove_column :notes, :collaborator_ids, :text
  end
end
