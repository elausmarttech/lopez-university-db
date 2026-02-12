require "test_helper"

class QuizAttemptTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(email: "attempt@test.com", password: "password123", password_confirmation: "password123", role: :user, first_name: "Attempt", last_name: "User")
    @course = Course.create!(title: "Test", description: "Desc")
    @quiz = @course.quizzes.create!(title: "Quiz 1")
  end

  test "passed is true when score is 70 or above" do
    a = QuizAttempt.create!(user: @user, quiz: @quiz, score: 70)
    assert a.passed
    a2 = QuizAttempt.create!(user: @user, quiz: @quiz, score: 69)
    assert_not a2.passed
  end
end
