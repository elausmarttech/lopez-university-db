# frozen_string_literal: true

class CreateQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :questions do |t|
      t.references :quiz, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.text :body, null: false
      t.integer :question_type, null: false
      t.text :option_a
      t.text :option_b
      t.text :option_c
      t.text :option_d
      t.string :correct_answer, null: false

      t.timestamps
    end

    add_index :questions, [:quiz_id, :position]
  end
end
