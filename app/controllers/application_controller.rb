class ApplicationController < ActionController::API
  rescue_from FraudScoring::InvalidPayloadError do |error|
    render json: { error: error.message }, status: :unprocessable_entity
  end

  rescue_from FraudScoring::ResourceLoadError do |error|
    render json: { error: error.message }, status: :service_unavailable
  end
end
