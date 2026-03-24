class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!
  before_action :set_user, only: :update

  def index
    @users = User.order(:email)
  end

  def update
    if @user == current_user
      redirect_to users_path, alert: "Voc\u00ea n\u00e3o pode alterar sua pr\u00f3pria role."
      return
    end

    if @user.update(user_params)
      redirect_to users_path, notice: "Role do usu\u00e1rio atualizada com sucesso."
    else
      @users = User.order(:email)
      flash.now[:alert] = "N\u00e3o foi poss\u00edvel atualizar a role do usu\u00e1rio."
      render :index, status: :unprocessable_content
    end
  end

  private

  def ensure_admin!
    redirect_to root_path, alert: "Acesso restrito a administradores." unless current_user.admin?
  end

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:role)
  end
end
