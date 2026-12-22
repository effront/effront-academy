# frozen_string_literal: true

class ExpandDifficultyLevels < ActiveRecord::Migration[8.1]
  # Expande dificuldade de 3 para 5 niveis sem perder dados.
  # Mapa antigo -> novo:
  #   beginner -> easy, intermediate -> medium, advanced -> hard.
  # lab_templates.difficulty e string; learning_paths.difficulty e enum integer.
  LAB_MAP = { "beginner" => "easy", "intermediate" => "medium", "advanced" => "hard" }.freeze

  def up
    change_column_default :lab_templates, :difficulty, "easy"
    LAB_MAP.each do |old_value, new_value|
      execute(
        ActiveRecord::Base.sanitize_sql_array(
          ["UPDATE lab_templates SET difficulty = ? WHERE difficulty = ?", new_value, old_value]
        )
      )
    end

    # learning_paths enum integer: 0,1,2 -> desloca +1 (easy=1, medium=2, hard=3).
    # foundational=0 e master=4 passam a existir, atribuidos explicitamente quando necessario.
    execute("UPDATE learning_paths SET difficulty = difficulty + 1")
  end

  def down
    execute("UPDATE learning_paths SET difficulty = difficulty - 1 WHERE difficulty BETWEEN 1 AND 3")

    LAB_MAP.each do |old_value, new_value|
      execute(
        ActiveRecord::Base.sanitize_sql_array(
          ["UPDATE lab_templates SET difficulty = ? WHERE difficulty = ?", old_value, new_value]
        )
      )
    end
    change_column_default :lab_templates, :difficulty, "beginner"
  end
end
