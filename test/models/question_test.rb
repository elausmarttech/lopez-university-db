require "test_helper"

class QuestionTest < ActiveSupport::TestCase
  setup do
    @course = Course.create!(title: "Test", description: "Desc")
    @quiz = @course.quizzes.create!(title: "Quiz 1")
  end

  test "correct? returns true for right true/false answer" do
    q = @quiz.questions.create!(position: 0, body: "Yes?", question_type: :true_false, correct_answer: "true")
    assert q.correct?("true")
    assert_not q.correct?("false")
  end

  test "correct? returns true for right multiple choice answer" do
    q = @quiz.questions.create!(position: 0, body: "Pick b", question_type: :multiple_choice,
      option_a: "A", option_b: "B", option_c: "C", option_d: "D", correct_answer: "b")
    assert q.correct?("b")
    assert_not q.correct?("a")
  end
end
