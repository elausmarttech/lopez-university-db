require "test_helper"

class AuthAndLearnerFlowTest < ActionDispatch::IntegrationTest
  def setup
    @admin = User.create!(email: "admin@test.com", password: "password123", password_confirmation: "password123", role: :admin, first_name: "Admin", last_name: "Test")
    @user = User.create!(email: "user@test.com", password: "password123", password_confirmation: "password123", role: :user, first_name: "Regular", last_name: "User")
    @course = Course.create!(title: "Python Basics", description: "Learn Python")
    @user.assigned_courses << @course
    @lesson1 = @course.lessons.create!(title: "Lesson 1", content: "Content 1")
    @lesson2 = @course.lessons.create!(title: "Lesson 2", content: "Content 2")
    @quiz = @course.quizzes.create!(title: "Quiz 1")
    @course.course_items.create!(position: 0, item: @lesson1)
    @course.course_items.create!(position: 1, item: @lesson2)
    @course.course_items.create!(position: 2, item: @quiz)
    @q1 = @quiz.questions.create!(position: 0, body: "True or false?", question_type: :true_false, correct_answer: "true")
    @q2 = @quiz.questions.create!(position: 1, body: "Pick one", question_type: :multiple_choice, option_a: "A", option_b: "B", option_c: "C", option_d: "D", correct_answer: "b")
  end

  test "sign in returns Authorization header" do
    post user_session_url(format: :json), params: { user: { email: @user.email, password: "password123" } }, as: :json, headers: { "Accept" => "application/json" }
    assert_response :success
    assert response.headers["Authorization"].present?
    assert_match(/^Bearer /, response.headers["Authorization"])
  end

  test "unauthenticated request to courses index returns 401" do
    get courses_url, as: :json
    assert_response :unauthorized
  end

  test "GET users/me returns current user when authenticated" do
    get "/users/me", headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    assert_equal "user@test.com", json.dig("user", "email")
    assert_equal "Regular", json.dig("user", "first_name")
    assert_equal "User", json.dig("user", "last_name")
    assert_equal 0, json.dig("user", "role")
  end

  test "GET users/me returns 401 when not authenticated" do
    get "/users/me", as: :json
    assert_response :unauthorized
  end

  test "authenticated user can list courses" do
    get courses_url, headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    assert json.is_a?(Array)
    assert_equal 1, json.length
    assert_equal "Python Basics", json.first["title"]
  end

  test "learner does not see unassigned courses" do
    other = Course.create!(title: "Other Course", description: "Not assigned")
    get courses_url, headers: jwt_headers(@user), as: :json
    assert_response :success
    titles = response.parsed_body.map { |c| c["title"] }
    assert_includes titles, "Python Basics"
    assert_not_includes titles, "Other Course"
  end

  test "admin can assign and unassign courses for a user" do
    patch admin_user_url(@user), params: { user: { assigned_course_ids: [@course.id] } }, headers: jwt_headers(@admin), as: :json
    assert_response :success
    assert_equal [@course.id], response.parsed_body["assigned_course_ids"]

    get admin_user_url(@user), headers: jwt_headers(@admin), as: :json
    assert_response :success
    assert_equal [@course.id], response.parsed_body["assigned_course_ids"]

    patch admin_user_url(@user), params: { user: { assigned_course_ids: [] } }, headers: jwt_headers(@admin), as: :json
    assert_response :success
    assert_equal [], response.parsed_body["assigned_course_ids"]
  end

  test "current_item returns first lesson when nothing completed" do
    get current_item_course_url(@course), headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    assert_equal "Lesson", json["item_type"]
    assert_equal @lesson1.id, json["item_id"]
    assert_equal "Lesson 1", json["item"]["title"]
  end

  test "complete_lesson then current_item returns next item" do
    course_item_lesson1 = @course.course_items.find_by(item: @lesson1)
    post complete_lesson_course_url(@course), params: { course_item_id: course_item_lesson1.id }, headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    assert json["next_item"].present?
    assert_equal "Lesson", json["next_item"]["item_type"]
    assert_equal @lesson2.id, json["next_item"]["item_id"]

    get current_item_course_url(@course), headers: jwt_headers(@user), as: :json
    assert_response :success
    assert_equal @lesson2.id, response.parsed_body["item_id"]
  end

  test "cannot complete lesson out of order" do
    course_item_lesson2 = @course.course_items.find_by(item: @lesson2)
    post complete_lesson_course_url(@course), params: { course_item_id: course_item_lesson2.id }, headers: jwt_headers(@user), as: :json
    assert_response :unprocessable_entity
    assert_includes response.parsed_body["error"], "order"
  end

  test "quiz show does not expose correct_answer" do
    # Complete lessons so user can access the quiz
    [ @lesson1, @lesson2 ].each do |lesson|
      ci = @course.course_items.find_by(item: lesson)
      @user.completions.create!(course_item: ci, completed_at: Time.current, passed: true)
    end
    get quiz_url(@quiz), headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    json["questions"].each do |q|
      assert_not q.key?("correct_answer")
    end
  end

  test "quiz submit with 70 percent correct passes and creates completion" do
    course_item_quiz = @course.course_items.find_by(item: @quiz)
    @user.completions.create!(course_item: @course.course_items.find_by(item: @lesson1), completed_at: Time.current, passed: true)
    @user.completions.create!(course_item: @course.course_items.find_by(item: @lesson2), completed_at: Time.current, passed: true)

    post submit_quiz_url(@quiz), params: { answers: { @q1.id => "true", @q2.id => "b" } }, headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    assert_equal 100, json["score"]
    assert_equal true, json["passed"]
    assert @user.completions.where(course_item: course_item_quiz, passed: true).exists?
  end

  test "quiz submit below 70 percent does not create completion" do
    @user.completions.create!(course_item: @course.course_items.find_by(item: @lesson1), completed_at: Time.current, passed: true)
    @user.completions.create!(course_item: @course.course_items.find_by(item: @lesson2), completed_at: Time.current, passed: true)
    course_item_quiz = @course.course_items.find_by(item: @quiz)

    post submit_quiz_url(@quiz), params: { answers: { @q1.id => "false", @q2.id => "a" } }, headers: jwt_headers(@user), as: :json
    assert_response :success
    json = response.parsed_body
    assert json["score"] < 70
    assert_equal false, json["passed"]
    assert_not @user.completions.where(course_item: course_item_quiz, passed: true).exists?
  end

  test "lesson video is persisted on admin update and returned by learner endpoint" do
    custom_url = "https://lopezinsurance.h5p.com/content/1292827157154259388/embed"
    patch admin_course_lesson_url(@course, @lesson1), params: { lesson: { title: @lesson1.title, content: @lesson1.content, video: custom_url } }, headers: jwt_headers(@admin), as: :json
    assert_response :success
    assert_equal custom_url, response.parsed_body["video"]

    get course_lesson_url(@course, @lesson1), headers: jwt_headers(@user), as: :json
    assert_response :success
    assert_equal custom_url, response.parsed_body["video"]
  end
end
