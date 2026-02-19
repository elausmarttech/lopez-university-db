class AddHeaderImageToCourses < ActiveRecord::Migration[8.0]
  def change
    add_reference :courses, :header_image, null: true, foreign_key: { to_table: :course_header_images }
  end
end
