require "json"
require "pathname"
require "zlib"

module FraudScoring
  class ReferenceStore
    APPROVAL_THRESHOLD = 0.6
    K = 5
    VECTOR_SIZE = 14
    DEFAULT_MCC_RISK = 0.5
    VALID_LABELS = %w[fraud legit].freeze
    REQUIRED_NORMALIZATION_KEYS = %w[
      max_amount
      max_installments
      amount_vs_avg_ratio
      max_minutes
      max_km
      max_tx_count_24h
      max_merchant_avg_amount
    ].freeze
    Reference = Data.define(:vector, :label)

    attr_reader :mcc_risk, :normalization, :references_path

    def self.from_env
      new(
        references_path: ENV.fetch(
          "RINHA_REFERENCES_PATH",
          Rails.root.join("resources", "official", "example-references.json").to_s
        ),
        normalization_path: ENV.fetch(
          "RINHA_NORMALIZATION_PATH",
          Rails.root.join("resources", "official", "normalization.json").to_s
        ),
        mcc_risk_path: ENV.fetch(
          "RINHA_MCC_RISK_PATH",
          Rails.root.join("resources", "official", "mcc_risk.json").to_s
        )
      )
    end

    def initialize(references_path:, normalization_path:, mcc_risk_path:)
      @references_path = Pathname(references_path)
      @normalization = load_json_file(Pathname(normalization_path))
      @mcc_risk = load_json_file(Pathname(mcc_risk_path))
      validate_normalization!(@normalization)
      validate_mcc_risk!(@mcc_risk)
      @references = load_references(@references_path)

      raise ResourceLoadError, "reference dataset must contain at least #{K} vectors" if @references.length < K
    rescue JSON::ParserError => error
      raise ResourceLoadError, "failed to parse reference data: #{error.message}"
    rescue Errno::ENOENT => error
      raise ResourceLoadError, "missing fraud scoring resource: #{error.message}"
    end

    def references_count
      @references.length
    end

    def score(query_vector)
      unless query_vector.is_a?(Array) && query_vector.length == VECTOR_SIZE && query_vector.all? { |value| value.is_a?(Numeric) && value.finite? }
        raise ArgumentError, "query vector must contain #{VECTOR_SIZE} numeric dimensions"
      end

      nearest_neighbors = []

      @references.each do |reference|
        nearest_neighbors << [ euclidean_distance(query_vector, reference.vector), reference.label ]
        nearest_neighbors.sort_by!(&:first)
        nearest_neighbors.pop if nearest_neighbors.length > K
      end

      fraud_count = nearest_neighbors.count { |(_, label)| label == "fraud" }
      fraud_score = fraud_count.fdiv(K)

      {
        approved: fraud_score < APPROVAL_THRESHOLD,
        fraud_score: fraud_score
      }
    end

    private

    def load_references(path)
      records = load_json_file(path)
      raise ResourceLoadError, "reference dataset must be a JSON array" unless records.is_a?(Array)

      records.map.with_index do |record, index|
        vector = record.fetch("vector")
        label = record.fetch("label")

        unless vector.is_a?(Array) && vector.length == VECTOR_SIZE && vector.all? { |value| value.is_a?(Numeric) && value.finite? }
          raise ResourceLoadError, "reference ##{index} must contain a #{VECTOR_SIZE}-dimension numeric vector"
        end

        raise ResourceLoadError, "reference ##{index} has invalid label #{label.inspect}" unless VALID_LABELS.include?(label)

        Reference.new(vector.map(&:to_f), label)
      rescue KeyError => error
        raise ResourceLoadError, "reference ##{index} is missing #{error.key}"
      end
    end

    def load_json_file(path)
      JSON.parse(read_file(path))
    end

    def validate_normalization!(data)
      raise ResourceLoadError, "normalization resource must be a JSON object" unless data.is_a?(Hash)

      REQUIRED_NORMALIZATION_KEYS.each do |key|
        value = data[key]
        raise ResourceLoadError, "normalization resource is missing #{key}" unless value
        raise ResourceLoadError, "normalization value #{key} must be a positive number" unless value.is_a?(Numeric) && value.positive?
      end
    end

    def validate_mcc_risk!(data)
      raise ResourceLoadError, "mcc risk resource must be a JSON object" unless data.is_a?(Hash)

      data.each do |key, value|
        raise ResourceLoadError, "mcc risk key must be a string" unless key.is_a?(String)
        raise ResourceLoadError, "mcc risk value for #{key} must be between 0.0 and 1.0" unless value.is_a?(Numeric) && value.finite? && value.between?(0.0, 1.0)
      end
    end

    def read_file(path)
      path.extname == ".gz" ? Zlib::GzipReader.open(path, &:read) : path.read
    end

    def euclidean_distance(left, right)
      Math.sqrt(
        left.zip(right).sum do |left_value, right_value|
          delta = left_value - right_value
          delta * delta
        end
      )
    end
  end
end
