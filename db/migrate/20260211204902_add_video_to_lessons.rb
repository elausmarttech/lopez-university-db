class AddVideoToLessons < ActiveRecord::Migration[8.0]
  def change
    add_column :lessons, :video, :string, default: "https://lopezinsurance.h5p.com/content/1292822698066434728/embed"
  end
end
