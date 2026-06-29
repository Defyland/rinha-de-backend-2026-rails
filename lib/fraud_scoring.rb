module FraudScoring
  class InvalidPayloadError < StandardError; end
  class ResourceLoadError < StandardError; end

  class << self
    def classify!(raw_payload)
      payload = Payload.parse!(raw_payload)
      vector = vectorizer.call(payload)
      store.score(vector)
    end

    def readiness
      active_store = store

      {
        status: "ready",
        mode: "study",
        reference_dataset: active_store.references_path.basename.to_s,
        references_count: active_store.references_count
      }
    rescue ResourceLoadError => error
      {
        status: "not_ready",
        mode: "study",
        error: error.message
      }
    end

    def store
      mutex.synchronize do
        @store ||= ReferenceStore.from_env
      end
    end

    def reset!
      mutex.synchronize do
        @store = nil
        @vectorizer = nil
      end
    end

    private

    def mutex
      @mutex ||= Mutex.new
    end

    def vectorizer
      active_store = store

      mutex.synchronize do
        @vectorizer ||= Vectorizer.new(
          normalization: active_store.normalization,
          mcc_risk: active_store.mcc_risk
        )
      end
    end
  end
end
