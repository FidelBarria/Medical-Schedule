class DoctorAvailability < ApplicationRecord
  belongs_to :doctor, class_name: "User", inverse_of: :doctor_availabilities
  has_one :appointment, dependent: :restrict_with_error

  validates :available_on, :start_time, presence: true
  validates :start_time, uniqueness: { scope: %i[doctor_id available_on], message: "já foi cadastrada para este dia" }
  validate :doctor_must_have_doctor_role

  scope :ordered, -> { order(:available_on, :start_time) }
  scope :upcoming, -> { where("available_on >= ?", Date.current) }
  scope :open_slots, -> { left_outer_joins(:appointment).where(appointments: { id: nil }) }

  def booking_label
    "#{doctor.email} - #{I18n.l(available_on)} às #{start_time.strftime("%H:%M")}"
  end

  private

  def doctor_must_have_doctor_role
    return if doctor&.doctor?

    errors.add(:doctor, "precisa ter a role doctor para definir disponibilidade")
  end
end
