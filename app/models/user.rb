class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  enum :role, { user: 0, admin: 1 }

  has_many :completions, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy
  has_many :course_assignments, dependent: :destroy
  has_many :assigned_courses, through: :course_assignments, source: :course
  has_many :lesson_section_completions, dependent: :destroy
  has_many :completed_lesson_sections, through: :lesson_section_completions, source: :lesson_section

  validates :first_name, presence: true, on: :create
  validates :last_name, presence: true, on: :create

  def full_name
    [ first_name, last_name ].compact_blank.join(" ").presence || email
  end
end
