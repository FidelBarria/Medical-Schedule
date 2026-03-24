class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :appointments, dependent: :destroy
  has_many :assigned_appointments, class_name: "Appointment", foreign_key: :doctor_id, dependent: :nullify, inverse_of: :doctor
  has_many :doctor_availabilities, foreign_key: :doctor_id, dependent: :destroy, inverse_of: :doctor
  has_one :anamnesis_template, foreign_key: :doctor_id, dependent: :destroy, inverse_of: :doctor
  before_validation :assign_initial_admin_role, on: :create

  enum :role, { patient: 0, doctor: 1, admin: 2 }

  private

  def assign_initial_admin_role
    self.role = :admin if User.count.zero?
  end
end
