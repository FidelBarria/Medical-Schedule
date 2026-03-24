class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    if current_user.patient?
      load_patient_dashboard
    elsif current_user.doctor?
      load_doctor_dashboard
    elsif current_user.admin?
      load_admin_dashboard
    end
  end

  private

  def load_patient_dashboard
    @upcoming_appointments = current_user.appointments.includes(:doctor).where("date >= ?", Date.current).ordered.limit(5)
    @recent_past_appointments = current_user.appointments.includes(:doctor).where("date < ?", Date.current).order(date: :desc, time: :desc).limit(5)
  end

  def load_doctor_dashboard
    @today_appointments = current_user.assigned_appointments.includes(:user).where(date: Date.current).ordered
    @upcoming_appointments = current_user.assigned_appointments.includes(:user).where("date > ?", Date.current).ordered.limit(8)
    @doctor_availability = current_user.doctor_availabilities.build(available_on: Date.current)
    @anamnesis_template = current_user.anamnesis_template || current_user.build_anamnesis_template(title: "Anamnese inicial")
    @open_availabilities = current_user.doctor_availabilities.upcoming.open_slots.ordered.limit(8)
    @reserved_availabilities = current_user.doctor_availabilities.upcoming.includes(:appointment).where.not(appointments: { id: nil }).references(:appointments).ordered.limit(8)
    build_doctor_chart_data
  end

  def load_admin_dashboard
    @users_count = User.count
    @patients_count = User.patient.count
    @doctors_count = User.doctor.count
    @appointments_count = Appointment.count
  end

  def build_doctor_chart_data
    range = Date.current..(Date.current + 6.days)
    grouped_appointments = current_user.assigned_appointments.where(date: range).group(:date).count
    grouped_open_slots = current_user.doctor_availabilities.open_slots.where(available_on: range).group(:available_on).count

    @doctor_chart_days = range.map { |day| I18n.l(day, format: "%d/%m") }
    @doctor_chart_appointments = range.map { |day| grouped_appointments[day] || 0 }
    @doctor_chart_open_slots = range.map { |day| grouped_open_slots[day] || 0 }
    @doctor_chart_summary = [@today_appointments.count, @upcoming_appointments.count, @open_availabilities.count, @reserved_availabilities.count]
  end
end
