# frozen_string_literal: true

class AddReportKeyToExamAttempts < ActiveRecord::Migration[8.1]
  def change
    # Chave do objeto no bucket privado de relatorios. O acesso passa a ser via
    # signed URL de curta duracao, entao nao guardamos mais URL publica.
    add_column :exam_attempts, :report_key, :string
  end
end
