class DoctorAvailabilitiesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_doctor!
  before_action :set_doctor_availability, only: :destroy

  def create
    @doctor_availability = current_user.doctor_availabilities.build(doctor_availability_params)

    if @doctor_availability.save
      redirect_to appointments_path(month: @doctor_availability.available_on.strftime("%Y-%m")), notice: "Horário disponível cadastrado com sucesso."
    else
      redirect_to appointments_path(month: selected_month, open_modal: "newAvailabilityModal"), alert: @doctor_availability.errors.full_messages.to_sentence
    end
  end

  def destroy
    month = @doctor_availability.available_on.strftime("%Y-%m")

    if @doctor_availability.destroy
      redirect_to appointments_path(month: month), notice: "Disponibilidade removida com sucesso."
    else
      redirect_to appointments_path(month: month), alert: @doctor_availability.errors.full_messages.to_sentence
    end
  end

  private

  def ensure_doctor!
    redirect_to root_path, alert: "Apenas médicos podem gerenciar disponibilidades." unless current_user.doctor?
  end

  def set_doctor_availability
    @doctor_availability = current_user.doctor_availabilities.find(params[:id])
  end

  def doctor_availability_params
    params.require(:doctor_availability).permit(:available_on, :start_time)
  end

  def selected_month
    return Date.current.strftime("%Y-%m") unless params[:doctor_availability]&.[](:available_on).present?

    Date.parse(params[:doctor_availability][:available_on]).strftime("%Y-%m")
  rescue ArgumentError
    Date.current.strftime("%Y-%m")
  end
end
