class CreateLessonSectionCompletions < ActiveRecord::Migration[8.0]
  def change
    create_table :lesson_section_completions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :lesson_section, null: false, foreign_key: true
      t.datetime :completed_at, null: false

      t.timestamps
    end
    add_index :lesson_section_completions, [ :user_id, :lesson_section_id ], unique: true
  end
end
