require "time"

module FraudScoring
  class Payload
    def self.parse!(raw_payload)
      new(raw_payload).parse!
    end

    def initialize(raw_payload)
      @payload = normalize_hash(raw_payload)
    end

    def parse!
      transaction = fetch_hash(@payload, "transaction")
      customer = fetch_hash(@payload, "customer")
      merchant = fetch_hash(@payload, "merchant")
      terminal = fetch_hash(@payload, "terminal")

      {
        id: fetch_string(@payload, "id"),
        amount: fetch_non_negative_number(transaction, "amount"),
        installments: fetch_positive_integer(transaction, "installments"),
        requested_at: fetch_time(transaction, "requested_at"),
        customer_avg_amount: fetch_positive_number(customer, "avg_amount"),
        customer_tx_count_24h: fetch_non_negative_integer(customer, "tx_count_24h"),
        known_merchants: fetch_string_array(customer, "known_merchants"),
        merchant_id: fetch_string(merchant, "id"),
        merchant_mcc: fetch_string(merchant, "mcc"),
        merchant_avg_amount: fetch_positive_number(merchant, "avg_amount"),
        terminal_is_online: fetch_boolean(terminal, "is_online"),
        terminal_card_present: fetch_boolean(terminal, "card_present"),
        km_from_home: fetch_non_negative_number(terminal, "km_from_home"),
        last_transaction: parse_last_transaction
      }
    end

    private

    def parse_last_transaction
      raw_last_transaction = fetch_value(@payload, "last_transaction")
      return nil if raw_last_transaction.nil?

      last_transaction = normalize_hash(raw_last_transaction)

      {
        timestamp: fetch_time(last_transaction, "timestamp"),
        km_from_current: fetch_non_negative_number(last_transaction, "km_from_current")
      }
    end

    def normalize_hash(value)
      if value.respond_to?(:to_unsafe_h)
        value.to_unsafe_h
      elsif value.respond_to?(:to_h)
        value.to_h
      else
        raise InvalidPayloadError, "payload must be a JSON object"
      end
    end

    def fetch_hash(hash, key)
      value = fetch_value(hash, key)
      normalize_hash(value)
    rescue InvalidPayloadError
      raise
    rescue StandardError
      raise InvalidPayloadError, "#{key} must be an object"
    end

    def fetch_string(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be a non-empty string" unless value.is_a?(String) && value.strip != ""

      value
    end

    def fetch_string_array(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be an array of strings" unless value.is_a?(Array) && value.all? { |item| item.is_a?(String) }

      value
    end

    def fetch_positive_integer(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be a positive integer" unless value.is_a?(Integer) && value.positive?

      value
    end

    def fetch_non_negative_integer(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be a non-negative integer" unless value.is_a?(Integer) && value >= 0

      value
    end

    def fetch_positive_number(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be a positive number" unless numeric?(value) && value.positive?

      value.to_f
    end

    def fetch_non_negative_number(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be a non-negative number" unless numeric?(value) && value >= 0

      value.to_f
    end

    def fetch_boolean(hash, key)
      value = fetch_value(hash, key)
      raise InvalidPayloadError, "#{key} must be a boolean" unless value == true || value == false

      value
    end

    def fetch_time(hash, key)
      Time.iso8601(fetch_string(hash, key)).utc
    rescue ArgumentError
      raise InvalidPayloadError, "#{key} must be a valid ISO8601 timestamp"
    end

    def fetch_value(hash, key)
      if hash.key?(key)
        hash[key]
      elsif hash.key?(key.to_sym)
        hash[key.to_sym]
      else
        raise InvalidPayloadError, "#{key} is required"
      end
    end

    def numeric?(value)
      value.is_a?(Numeric) && value.finite?
    end
  end
end
