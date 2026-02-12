# frozen_string_literal: true

class CreateQuizzes < ActiveRecord::Migration[8.0]
  def change
    create_table :quizzes do |t|
      t.references :course, null: false, foreign_key: true
      t.string :title, null: false

      t.timestamps
    end
  end
end
