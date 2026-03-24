class Appointment < ApplicationRecord
  belongs_to :user
  belongs_to :doctor, class_name: "User", optional: true
  belongs_to :doctor_availability, optional: true

  enum :status, { confirmed: 0, canceled: 1 }

  before_validation :sync_schedule_from_availability
  before_validation :set_confirmed_status, on: :create

  validates :doctor_availability, presence: true
  validates :doctor_id, :date, :time, :status, presence: true
  validates :doctor_availability_id, uniqueness: { message: "já foi reservada por outro paciente" }, allow_nil: true
  validates :doctor_id, uniqueness: { scope: %i[date time], message: "já possui uma consulta confirmada nesse horário" }, allow_nil: true
  validate :doctor_availability_is_open
  validate :anamnesis_answers_required_when_template_present, on: :create

  scope :ordered, -> { order(:date, :time) }

  private

  def sync_schedule_from_availability
    return unless doctor_availability

    self.doctor = doctor_availability.doctor
    self.date = doctor_availability.available_on
    self.time = doctor_availability.start_time
  end

  def set_confirmed_status
    self.status ||= :confirmed
  end

  def doctor_availability_is_open
    return unless doctor_availability

    existing_appointment = doctor_availability.appointment
    return if existing_appointment.blank? || existing_appointment == self

    errors.add(:doctor_availability, "já foi reservada por outro paciente")
  end

  def anamnesis_answers_required_when_template_present
    return unless doctor&.anamnesis_template.present?

    missing_questions = doctor.anamnesis_template.questions.select do |question|
      anamnesis_answers.to_h[question].to_s.strip.blank?
    end

    errors.add(:anamnesis_answers, "precisa responder todas as perguntas da anamnese") if missing_questions.any?
  end
end
