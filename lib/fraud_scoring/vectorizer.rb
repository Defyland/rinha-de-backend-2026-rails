module FraudScoring
  class Vectorizer
    def initialize(normalization:, mcc_risk:)
      @normalization = normalization
      @mcc_risk = mcc_risk
    end

    def call(payload)
      [
        clamp(payload[:amount] / normalization.fetch("max_amount")),
        clamp(payload[:installments].fdiv(normalization.fetch("max_installments"))),
        clamp((payload[:amount] / payload[:customer_avg_amount]) / normalization.fetch("amount_vs_avg_ratio")),
        payload[:requested_at].hour.fdiv(23),
        weekday_index(payload[:requested_at]).fdiv(6),
        minutes_since_last_transaction(payload),
        km_from_last_transaction(payload),
        clamp(payload[:km_from_home] / normalization.fetch("max_km")),
        clamp(payload[:customer_tx_count_24h].fdiv(normalization.fetch("max_tx_count_24h"))),
        payload[:terminal_is_online] ? 1.0 : 0.0,
        payload[:terminal_card_present] ? 1.0 : 0.0,
        payload[:known_merchants].include?(payload[:merchant_id]) ? 0.0 : 1.0,
        mcc_risk.fetch(payload[:merchant_mcc], ReferenceStore::DEFAULT_MCC_RISK).to_f,
        clamp(payload[:merchant_avg_amount] / normalization.fetch("max_merchant_avg_amount"))
      ]
    end

    private

    attr_reader :mcc_risk, :normalization

    def clamp(value)
      [ [ value.to_f, 0.0 ].max, 1.0 ].min
    end

    def weekday_index(timestamp)
      (timestamp.wday + 6) % 7
    end

    def minutes_since_last_transaction(payload)
      return -1.0 unless payload[:last_transaction]

      minutes = (payload[:requested_at] - payload[:last_transaction][:timestamp]) / 60.0
      clamp(minutes / normalization.fetch("max_minutes"))
    end

    def km_from_last_transaction(payload)
      return -1.0 unless payload[:last_transaction]

      clamp(payload[:last_transaction][:km_from_current] / normalization.fetch("max_km"))
    end
  end
end
