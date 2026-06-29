require "test_helper"

class FraudScoringReferenceStoreTest < ActiveSupport::TestCase
  setup do
    @store = FraudScoring::ReferenceStore.new(
      references_path: Rails.root.join("test/fixtures/files/reference-dataset.json"),
      normalization_path: Rails.root.join("resources/official/normalization.json"),
      mcc_risk_path: Rails.root.join("resources/official/mcc_risk.json")
    )
  end

  test "scores a legit query below the approval threshold" do
    decision = @store.score(legit_vector)

    assert_equal true, decision[:approved]
    assert_equal 0.4, decision[:fraud_score]
  end

  test "scores a fraud query at or above the approval threshold" do
    decision = @store.score(fraud_vector)

    assert_equal false, decision[:approved]
    assert_equal 1.0, decision[:fraud_score]
  end

  private

  def legit_vector
    [ 0.0041, 0.1667, 0.05, 0.7826, 0.3333, -1, -1, 0.0292, 0.15, 0, 1, 0, 0.15, 0.006 ]
  end

  def fraud_vector
    [ 0.9506, 0.8333, 1.0, 0.2174, 0.8333, -1, -1, 0.9523, 1.0, 0, 1, 1, 0.75, 0.0055 ]
  end
end
