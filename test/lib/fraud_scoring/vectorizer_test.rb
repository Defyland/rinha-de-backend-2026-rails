require "json"
require "test_helper"

class FraudScoringVectorizerTest < ActiveSupport::TestCase
  test "vectorizes the official legit example with null last_transaction" do
    vector = vectorizer.call(FraudScoring::Payload.parse!(official_legit_payload))

    assert_vector_close(
      [ 0.0041, 0.1667, 0.05, 0.7826, 0.3333, -1.0, -1.0, 0.0292, 0.15, 0.0, 1.0, 0.0, 0.15, 0.006 ],
      vector
    )
  end

  test "vectorizes the official fraud example with an unknown merchant" do
    vector = vectorizer.call(FraudScoring::Payload.parse!(official_fraud_payload))

    assert_vector_close(
      [ 0.9506, 0.8333, 1.0, 0.2174, 0.8333, -1.0, -1.0, 0.9523, 1.0, 0.0, 1.0, 1.0, 0.75, 0.0055 ],
      vector
    )
  end

  test "falls back to MCC risk 0.5 when the category is unknown" do
    payload = official_legit_payload.deep_dup
    payload["merchant"]["mcc"] = "9998"

    vector = vectorizer.call(FraudScoring::Payload.parse!(payload))

    assert_in_delta 0.5, vector[12], 0.0001
  end

  private

  def vectorizer
    @vectorizer ||= FraudScoring::Vectorizer.new(
      normalization: JSON.parse(Rails.root.join("resources/official/normalization.json").read),
      mcc_risk: JSON.parse(Rails.root.join("resources/official/mcc_risk.json").read)
    )
  end

  def assert_vector_close(expected, actual)
    assert_equal expected.length, actual.length

    expected.zip(actual).each_with_index do |(expected_value, actual_value), index|
      assert_in_delta expected_value, actual_value, 0.0001, "dimension #{index} mismatch"
    end
  end

  def official_legit_payload
    {
      "id" => "tx-1329056812",
      "transaction" => {
        "amount" => 41.12,
        "installments" => 2,
        "requested_at" => "2026-03-11T18:45:53Z"
      },
      "customer" => {
        "avg_amount" => 82.24,
        "tx_count_24h" => 3,
        "known_merchants" => [ "MERC-003", "MERC-016" ]
      },
      "merchant" => {
        "id" => "MERC-016",
        "mcc" => "5411",
        "avg_amount" => 60.25
      },
      "terminal" => {
        "is_online" => false,
        "card_present" => true,
        "km_from_home" => 29.2331036248
      },
      "last_transaction" => nil
    }
  end

  def official_fraud_payload
    {
      "id" => "tx-3330991687",
      "transaction" => {
        "amount" => 9505.97,
        "installments" => 10,
        "requested_at" => "2026-03-14T05:15:12Z"
      },
      "customer" => {
        "avg_amount" => 81.28,
        "tx_count_24h" => 20,
        "known_merchants" => [ "MERC-008", "MERC-007", "MERC-005" ]
      },
      "merchant" => {
        "id" => "MERC-068",
        "mcc" => "7802",
        "avg_amount" => 54.86
      },
      "terminal" => {
        "is_online" => false,
        "card_present" => true,
        "km_from_home" => 952.27
      },
      "last_transaction" => nil
    }
  end
end
