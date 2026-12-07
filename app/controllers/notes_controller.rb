class NotesController < ApplicationController
  before_action :require_login
  before_action :set_note, only: [ :destroy, :share, :revoke, :edit, :update ]

  def index
    @notes = Note.available_to(current_user).order(created_at: :desc)
  end

  def new
    @note = Note.new
  end

  def create
    @note = current_user.notes.build(note_params)
    if @note.save
      redirect_to root_path, notice: "Заметка создана!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # --- ОТЛАДКА (смотри в терминале) ---
    puts "=== УДАЛЕНИЕ: параметры remove_files: #{params[:note][:remove_files].inspect} ==="

    # 1. Удаляем файлы, если они есть в параметрах
    if params[:note][:remove_files].present?
      # Перебираем все прикрепленные файлы
      @note.files.each do |file|
        # Если signed_id файла есть в списке на удаление
        if params[:note][:remove_files].include?(file.signed_id)
          file.purge # Мгновенное удаление
        end
      end
    end

    # 2. Обновляем текстовые поля (без файлов)
    @note.assign_attributes(note_params_without_files)

    # 3. Прикрепляем новые файлы (если выбраны)
    if params[:note][:files].present?
      @note.files.attach(params[:note][:files])
    end

    # 4. Сохраняем
    if @note.save
      redirect_to notes_path, notice: "Заметка обновлена!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @note.user == current_user
      @note.destroy
      redirect_back fallback_location: root_path, notice: "Заметка удалена!"
    else
      redirect_back fallback_location: root_path, alert: "Удалять заметку может только её автор."
    end
  end

  def share
    @note.share!
    redirect_back fallback_location: root_path, notice: "Ссылка создана!"
  end

  def revoke
    @note.revoke_share!
    redirect_back fallback_location: root_path, notice: "Ссылка отозвана!"
  end

  private

  def set_note
    @note = Note.available_to(current_user).find(params[:id])
  end

  # Для создания (разрешаем файлы)
  def note_params
    params.require(:note).permit(:title, :tag, :body, :shared_editing, files: [])
  end

  # Для обновления (без файлов, чтобы не перезаписать)
  def note_params_without_files
    params.require(:note).permit(:title, :tag, :body, :shared_editing)
  end
end
