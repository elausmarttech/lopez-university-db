# frozen_string_literal: true

class CreateCompletions < ActiveRecord::Migration[8.0]
  def change
    create_table :completions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :course_item, null: false, foreign_key: true
      t.datetime :completed_at, null: false
      t.boolean :passed, null: false

      t.timestamps
    end

    add_index :completions, [:user_id, :course_item_id], unique: true
  end
end
