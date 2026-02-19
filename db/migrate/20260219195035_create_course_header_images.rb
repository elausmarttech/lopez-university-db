class CreateCourseHeaderImages < ActiveRecord::Migration[8.0]
  def change
    create_table :course_header_images do |t|
      t.string :google_drive_file_id
      t.string :label

      t.timestamps
    end
    add_index :course_header_images, :google_drive_file_id
  end
end
