class QuizzesController < ApplicationController
  before_action :authenticate_user!

  def show
    quiz = Quiz.find(params[:id])
    return head :not_found unless can_access_course?(quiz.course)
    unless can_access_quiz?(quiz)
      return render json: { error: "Complete previous items first" }, status: :forbidden
    end
    payload = quiz_show_json(quiz)

    # Review mode: only after the user has passed/completed this quiz.
    attempt = latest_passed_attempt_for(quiz)
    if attempt
      payload["score"] = attempt.score
      payload["passed"] = true
      payload["question_results"] = question_results_for_attempt(quiz, attempt)
    end

    render json: payload
  end

  def submit
    quiz = Quiz.find(params[:id])
    return head :not_found unless can_access_course?(quiz.course)
    unless can_access_quiz?(quiz)
      return render json: { error: "Complete previous items first" }, status: :forbidden
    end

    answers = params.require(:answers).permit!.to_h
    score, question_results, normalized_answers = compute_score_and_results(quiz, answers)
    attempt = current_user.quiz_attempts.build(quiz: quiz, score: score)
    attempt.answers = normalized_answers if attempt.respond_to?(:answers=)
    attempt.save!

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
      course_complete: next_item.nil? && attempt.passed,
      question_results: question_results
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

  def latest_passed_attempt_for(quiz)
    current_user.quiz_attempts.where(quiz: quiz, passed: true).order(created_at: :desc).first
  end

  def question_results_for_attempt(quiz, attempt)
    questions = quiz.questions.order(:position)
    answers = (attempt.respond_to?(:answers) && attempt.answers) || {}
    questions.map do |q|
      user_answer = answers[q.id.to_s] || answers[q.id]
      {
        question_id: q.id,
        correct: q.correct?(user_answer),
        correct_answer: q.correct_answer.to_s
      }
    end
  end

  def compute_score_and_results(quiz, answers)
    questions = quiz.questions.order(:position)
    return [0, [], {}] if questions.empty?

    normalized_answers = answers.to_h.transform_keys(&:to_s)
    results = questions.map do |q|
      user_answer = normalized_answers[q.id.to_s]
      {
        question_id: q.id,
        correct: q.correct?(user_answer),
        correct_answer: q.correct_answer.to_s
      }
    end

    correct_count = results.count { |r| r[:correct] }
    score = (correct_count.to_f / questions.size * 100).round(2)
    [score, results, normalized_answers]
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
