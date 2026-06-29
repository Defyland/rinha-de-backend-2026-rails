class FraudScoresController < ApplicationController
  def create
    render json: FraudScoring.classify!(params.to_unsafe_h)
  end
end
