require "test_helper"

class FraudScoreContractTest < ActionDispatch::IntegrationTest
  setup do
    @original_references_path = ENV["RINHA_REFERENCES_PATH"]
    @original_normalization_path = ENV["RINHA_NORMALIZATION_PATH"]
    @original_mcc_risk_path = ENV["RINHA_MCC_RISK_PATH"]

    ENV["RINHA_REFERENCES_PATH"] = Rails.root.join("test/fixtures/files/reference-dataset.json").to_s
    ENV["RINHA_NORMALIZATION_PATH"] = Rails.root.join("resources/official/normalization.json").to_s
    ENV["RINHA_MCC_RISK_PATH"] = Rails.root.join("resources/official/mcc_risk.json").to_s
    FraudScoring.reset!
  end

  teardown do
    ENV["RINHA_REFERENCES_PATH"] = @original_references_path
    ENV["RINHA_NORMALIZATION_PATH"] = @original_normalization_path
    ENV["RINHA_MCC_RISK_PATH"] = @original_mcc_risk_path
    FraudScoring.reset!
  end

  test "ready endpoint reports the active dataset" do
    get "/ready"

    assert_response :success
    assert_equal(
      {
        "status" => "ready",
        "mode" => "study",
        "reference_dataset" => "reference-dataset.json",
        "references_count" => 10
      },
      JSON.parse(response.body)
    )
  end

  test "fraud score endpoint approves the official legit example" do
    post "/fraud-score", params: official_legit_payload, as: :json

    assert_response :success
    assert_equal({ "approved" => true, "fraud_score" => 0.4 }, JSON.parse(response.body))
  end

  test "fraud score endpoint rejects the official fraud example" do
    post "/fraud-score", params: official_fraud_payload, as: :json

    assert_response :success
    assert_equal({ "approved" => false, "fraud_score" => 1.0 }, JSON.parse(response.body))
  end

  test "fraud score endpoint fails loud on invalid payloads" do
    post "/fraud-score", params: {}, as: :json

    assert_response :unprocessable_entity
    assert_equal({ "error" => "transaction is required" }, JSON.parse(response.body))
  end

  private

  def official_legit_payload
    {
      id: "tx-1329056812",
      transaction: {
        amount: 41.12,
        installments: 2,
        requested_at: "2026-03-11T18:45:53Z"
      },
      customer: {
        avg_amount: 82.24,
        tx_count_24h: 3,
        known_merchants: [ "MERC-003", "MERC-016" ]
      },
      merchant: {
        id: "MERC-016",
        mcc: "5411",
        avg_amount: 60.25
      },
      terminal: {
        is_online: false,
        card_present: true,
        km_from_home: 29.2331036248
      },
      last_transaction: nil
    }
  end

  def official_fraud_payload
    {
      id: "tx-3330991687",
      transaction: {
        amount: 9505.97,
        installments: 10,
        requested_at: "2026-03-14T05:15:12Z"
      },
      customer: {
        avg_amount: 81.28,
        tx_count_24h: 20,
        known_merchants: [ "MERC-008", "MERC-007", "MERC-005" ]
      },
      merchant: {
        id: "MERC-068",
        mcc: "7802",
        avg_amount: 54.86
      },
      terminal: {
        is_online: false,
        card_present: true,
        km_from_home: 952.27
      },
      last_transaction: nil
    }
  end
end
