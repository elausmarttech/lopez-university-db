# frozen_string_literal: true

class CreateCourseItems < ActiveRecord::Migration[8.0]
  def change
    create_table :course_items do |t|
      t.references :course, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.string :item_type, null: false
      t.bigint :item_id, null: false

      t.timestamps
    end

    add_index :course_items, [:course_id, :position]
    add_index :course_items, [:item_type, :item_id]
  end
end
