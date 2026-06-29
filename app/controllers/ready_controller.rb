class ReadyController < ApplicationController
  def show
    render json: { status: "ready", mode: "bootstrap" }
  end
end
