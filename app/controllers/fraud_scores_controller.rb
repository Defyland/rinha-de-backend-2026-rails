class FraudScoresController < ApplicationController
  def create
    render json: {
      error: "fraud scoring is not implemented in this bootstrap",
      mode: "bootstrap"
    }, status: :not_implemented
  end
end
