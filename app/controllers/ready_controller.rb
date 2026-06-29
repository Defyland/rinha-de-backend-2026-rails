class ReadyController < ApplicationController
  def show
    readiness = FraudScoring.readiness
    status = readiness[:status] == "ready" ? :ok : :service_unavailable

    render json: readiness, status: status
  end
end
