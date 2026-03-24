class AnamnesisTemplatesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_doctor!

  def create
    @anamnesis_template = current_user.build_anamnesis_template
    save_template
  end

  def update
    @anamnesis_template = current_user.anamnesis_template
    save_template
  end

  private

  def ensure_doctor!
    redirect_to root_path, alert: "Apenas médicos podem configurar a anamnese." unless current_user.doctor?
  end

  def save_template
    @anamnesis_template.assign_attributes(anamnesis_template_params)

    if @anamnesis_template.save
      redirect_to dashboard_path, notice: "Formulário de anamnese salvo com sucesso."
    else
      redirect_to dashboard_path, alert: @anamnesis_template.errors.full_messages.to_sentence
    end
  end

  def anamnesis_template_params
    params.require(:anamnesis_template).permit(:title, :questions_text)
  end
end
