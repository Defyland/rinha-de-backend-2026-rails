Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "/ready", to: "ready#show"
  post "/fraud-score", to: "fraud_scores#create"
end
