class QuizzesController < ApplicationController
  before_action :authenticate_user!

  def show
    quiz = Quiz.find(params[:id])
    return head :not_found unless can_access_course?(quiz.course)
    unless can_access_quiz?(quiz)
      return render json: { error: "Complete previous items first" }, status: :forbidden
    end
    render json: quiz_show_json(quiz)
  end

  def submit
    quiz = Quiz.find(params[:id])
    return head :not_found unless can_access_course?(quiz.course)
    unless can_access_quiz?(quiz)
      return render json: { error: "Complete previous items first" }, status: :forbidden
    end

    answers = params.require(:answers).permit!.to_h
    score = compute_score(quiz, answers)
    attempt = current_user.quiz_attempts.create!(quiz: quiz, score: score)

    if attempt.passed
      course_item = CourseItem.find_by(item: quiz)
      current_user.completions.find_or_create_by!(course_item: course_item) do |c|
        c.completed_at = Time.current
        c.passed = true
      end
    end

    next_item = quiz.course.next_item_for(current_user)
    render json: {
      score: score,
      passed: attempt.passed,
      message: attempt.passed ? "Quiz passed" : "Score below 70%. You can try again.",
      next_item: next_item ? { id: next_item.id, item_type: next_item.item_type, item_id: next_item.item_id, title: next_item.item.title } : nil,
      course_complete: next_item.nil? && attempt.passed
    }
  end

  private

  def can_access_course?(course)
    current_user.admin? || current_user.assigned_courses.include?(course)
  end

  def can_access_quiz?(quiz)
    next_item = quiz.course.next_item_for(current_user)
    return true if next_item&.item == quiz
    completed = quiz.course.completed_item_ids_for(current_user)
    course_item = CourseItem.find_by(course: quiz.course, item: quiz)
    course_item && completed.include?(course_item.id)
  end

  def compute_score(quiz, answers)
    questions = quiz.questions.order(:position)
    return 0 if questions.empty?
    correct = questions.count { |q| q.correct?(answers[q.id.to_s] || answers[q.id]) }
    (correct.to_f / questions.size * 100).round(2)
  end

  def quiz_show_json(quiz)
    questions = quiz.questions.order(:position).map do |q|
      {
        id: q.id,
        position: q.position,
        body: q.body,
        question_type: q.question_type,
        options: q.options_for_display
      }
    end
    quiz.as_json(only: [:id, :title]).merge("questions" => questions)
  end
end
