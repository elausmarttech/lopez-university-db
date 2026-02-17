class CreateLessonSections < ActiveRecord::Migration[8.0]
  def change
    create_table :lesson_sections do |t|
      t.references :lesson, null: false, foreign_key: true
      t.integer :position, default: 0, null: false
      t.string :title, null: false
      t.text :content, null: false
      t.string :video, default: "https://lopezinsurance.h5p.com/content/1292822698066434728/embed"

      t.timestamps
    end
  end
end
