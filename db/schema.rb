# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_02_13_203147) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "completions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "course_item_id", null: false
    t.datetime "completed_at", null: false
    t.boolean "passed", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_item_id"], name: "index_completions_on_course_item_id"
    t.index ["user_id", "course_item_id"], name: "index_completions_on_user_id_and_course_item_id", unique: true
    t.index ["user_id"], name: "index_completions_on_user_id"
  end

  create_table "course_assignments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_course_assignments_on_course_id"
    t.index ["user_id", "course_id"], name: "index_course_assignments_on_user_id_and_course_id", unique: true
    t.index ["user_id"], name: "index_course_assignments_on_user_id"
  end

  create_table "course_items", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.integer "position", default: 0, null: false
    t.string "item_type", null: false
    t.bigint "item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id", "position"], name: "index_course_items_on_course_id_and_position"
    t.index ["course_id"], name: "index_course_items_on_course_id"
    t.index ["item_type", "item_id"], name: "index_course_items_on_item_type_and_item_id"
  end

  create_table "courses", force: :cascade do |t|
    t.string "title", null: false
    t.text "description", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "default", default: false, null: false
  end

  create_table "jwt_denylist", force: :cascade do |t|
    t.string "jti", null: false
    t.datetime "exp", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["jti"], name: "index_jwt_denylist_on_jti"
  end

  create_table "lesson_sections", force: :cascade do |t|
    t.bigint "lesson_id", null: false
    t.integer "position", default: 0, null: false
    t.string "title", null: false
    t.text "content", null: false
    t.string "video", default: "https://lopezinsurance.h5p.com/content/1292822698066434728/embed"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_id"], name: "index_lesson_sections_on_lesson_id"
  end

  create_table "lessons", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.string "title", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "video", default: "https://lopezinsurance.h5p.com/content/1292822698066434728/embed"
    t.index ["course_id"], name: "index_lessons_on_course_id"
  end

  create_table "questions", force: :cascade do |t|
    t.bigint "quiz_id", null: false
    t.integer "position", default: 0, null: false
    t.text "body", null: false
    t.integer "question_type", null: false
    t.text "option_a"
    t.text "option_b"
    t.text "option_c"
    t.text "option_d"
    t.string "correct_answer", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quiz_id", "position"], name: "index_questions_on_quiz_id_and_position"
    t.index ["quiz_id"], name: "index_questions_on_quiz_id"
  end

  create_table "quiz_attempts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "quiz_id", null: false
    t.decimal "score", precision: 5, scale: 2, null: false
    t.boolean "passed", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quiz_id"], name: "index_quiz_attempts_on_quiz_id"
    t.index ["user_id"], name: "index_quiz_attempts_on_user_id"
  end

  create_table "quizzes", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_quizzes_on_course_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "last_name"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "completions", "course_items"
  add_foreign_key "completions", "users"
  add_foreign_key "course_assignments", "courses"
  add_foreign_key "course_assignments", "users"
  add_foreign_key "course_items", "courses"
  add_foreign_key "lesson_sections", "lessons"
  add_foreign_key "lessons", "courses"
  add_foreign_key "questions", "quizzes"
  add_foreign_key "quiz_attempts", "quizzes"
  add_foreign_key "quiz_attempts", "users"
  add_foreign_key "quizzes", "courses"
end
