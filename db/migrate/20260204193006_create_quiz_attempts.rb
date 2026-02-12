# frozen_string_literal: true

class CreateQuizAttempts < ActiveRecord::Migration[8.0]
  def change
    create_table :quiz_attempts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :quiz, null: false, foreign_key: true
      t.decimal :score, precision: 5, scale: 2, null: false
      t.boolean :passed, null: false

      t.timestamps
    end
  end
end
