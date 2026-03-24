class HomeController < ApplicationController
  def index
    @login_user = User.new
    @signup_user = User.new
    @minimum_password_length = User.password_length.min
    @auth_modal = params[:auth_modal]
  end
end
