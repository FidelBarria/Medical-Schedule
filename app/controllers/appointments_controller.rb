class AppointmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_appointment, only: %i[show edit update destroy]
  before_action :load_bookable_slots, only: %i[new create edit update]

  def index
    @appointment = current_user.appointments.build
    prepare_index_page
    @open_modal = params[:open_modal]
    @open_modal_date = params[:open_date]
  end

  def show
  end

  def new
    redirect_to appointments_path(month: selected_month.strftime("%Y-%m"), open_modal: "newAppointmentModal", open_date: params[:open_date])
  end

  def create
    @appointment = current_user.appointments.build(appointment_params)

    if @appointment.save
      redirect_to appointments_path(month: @appointment.date&.strftime("%Y-%m")), notice: "Consulta confirmada com sucesso."
    else
      flash.now[:alert] = @appointment.errors.full_messages.to_sentence
      prepare_index_page
      @open_modal = "newAppointmentModal"
      @open_modal_date = @appointment.date&.iso8601
      render :index, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @appointment.update(appointment_params)
      redirect_to appointments_path(month: @appointment.date&.strftime("%Y-%m")), notice: "Consulta atualizada com sucesso."
    else
      flash.now[:alert] = @appointment.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    appointment_month = @appointment.date&.strftime("%Y-%m")
    @appointment.destroy

    redirect_to appointments_path(month: appointment_month), notice: "Consulta removida com sucesso."
  end

  private

  def set_appointment
    @appointment = appointment_scope.find(params[:id])
  end

  def load_bookable_slots
    @bookable_slots = available_slots_for_form
  end

  def appointment_params
    params.require(:appointment).permit(:doctor_availability_id, anamnesis_answers: {})
  end

  def selected_month
    return Date.current unless params[:month].present?

    Date.strptime(params[:month], "%Y-%m")
  rescue ArgumentError
    Date.current
  end

  def prepare_index_page
    @month = selected_month.beginning_of_month
    calendar_range = @month.beginning_of_week(:sunday)..@month.end_of_month.end_of_week(:sunday)

    @appointments = Appointment.includes(:user, :doctor)
                               .where(date: calendar_range)
                               .ordered
    @appointments_by_date = @appointments.group_by(&:date)
    @calendar_days = calendar_range.to_a
    @bookable_slots ||= available_slots_for_form
    @calendar_bookable_slots = @bookable_slots.select { |slot| calendar_range.cover?(slot.available_on) }
    @bookable_slots_by_date = @calendar_bookable_slots.group_by(&:available_on)
    @month_bookable_slots = @bookable_slots.select { |slot| slot.available_on.month == @month.month && slot.available_on.year == @month.year }
    @anamnesis_templates_by_doctor = AnamnesisTemplate.includes(:doctor).each_with_object({}) do |template, hash|
      hash[template.doctor_id] = {
        title: template.title,
        questions: template.questions
      }
    end
    @doctor_availability = current_user.doctor? ? current_user.doctor_availabilities.build(available_on: Date.current) : nil
    @doctor_availabilities = if current_user.doctor?
                               current_user.doctor_availabilities.includes(:appointment).upcoming.ordered
                                           .select { |slot| slot.available_on.month == @month.month && slot.available_on.year == @month.year }
                             else
                               []
                             end
  end

  def available_slots_for_form
    slots = DoctorAvailability.includes(:doctor, :appointment).upcoming.ordered.open_slots.to_a
    return slots unless @appointment&.doctor_availability

    (slots + [@appointment.doctor_availability]).uniq.sort_by { |slot| [slot.available_on, slot.start_time] }
  end

  def appointment_scope
    return Appointment.all if current_user.admin?
    return Appointment.where(doctor: current_user).or(Appointment.where(user: current_user)) if current_user.doctor?

    current_user.appointments
  end
end
