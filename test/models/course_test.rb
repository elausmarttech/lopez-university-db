require "test_helper"

class CourseTest < ActiveSupport::TestCase
  test "next_item_for returns first item when user has no completions" do
    course = Course.create!(title: "Test", description: "Desc")
    lesson = course.lessons.create!(title: "L1", content: "C1")
    course.course_items.create!(position: 0, item: lesson)
    user = User.create!(email: "u@course.com", password: "pass1234", password_confirmation: "pass1234", role: :user, first_name: "First", last_name: "User")
    assert_equal course.course_items.first, course.next_item_for(user)
  end

  test "next_item_for returns nil when all completed" do
    course = Course.create!(title: "T", description: "D")
    lesson = course.lessons.create!(title: "L", content: "C")
    ci = course.course_items.create!(position: 0, item: lesson)
    user = User.create!(email: "u2@course.com", password: "pass1234", password_confirmation: "pass1234", role: :user, first_name: "Second", last_name: "User")
    user.completions.create!(course_item: ci, completed_at: Time.current, passed: true)
    assert_nil course.next_item_for(user)
  end
end
