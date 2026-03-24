class AnamnesisTemplate < ApplicationRecord
  belongs_to :doctor, class_name: "User", inverse_of: :anamnesis_template

  validates :title, presence: true
  validate :must_have_at_least_one_question

  def questions
    Array(questions_data).map(&:to_s).map(&:strip).reject(&:blank?)
  end

  def questions=(value)
    self.questions_data = Array(value).map(&:to_s).map(&:strip).reject(&:blank?)
  end

  def questions_text
    questions.join("\n")
  end

  def questions_text=(value)
    self.questions = value.to_s.lines.map(&:strip)
  end

  private

  def must_have_at_least_one_question
    errors.add(:questions_data, "deve ter ao menos uma pergunta") if questions.empty?
  end
end
