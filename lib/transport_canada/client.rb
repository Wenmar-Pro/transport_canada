# frozen_string_literal: true

module TransportCanada
  # Ruby client responsible for communicating with the Transport Canada Vehicle Recall API.
  class Client
    attr_reader :configuration, :connection

    def initialize(configuration: TransportCanada.configuration, connection: nil)
      @configuration = configuration
      @connection = connection || build_connection
    end

    # Retrieve the recall records for the supplied VIN.
    #
    # @param vin [String]
    # @param cache [Boolean] whether to read/write via the configured cache store
    # @param cache_store [#fetch, nil]
    # @param expires_in [Integer, nil] override the TTL per call
    # @return [Array<TransportCanada::Models::Recall>]
    def get_recalls(vin, cache: true, cache_store: nil, expires_in: nil)
      store = cache_store || configuration.cache_store
      ttl = expires_in || configuration.cache_expires_in

      if cache && cacheable?(store)
        fetch_with_cache(store, cache_key_for(vin), ttl) { fetch_recalls(vin) }
      else
        fetch_recalls(vin)
      end
    end

    private

    def fetch_recalls(vin)
      response = request do
        connection.get("recall/vin/#{vin}") do |req|
          req.params["format"] = "json"
        end
      end

      payload = parse_body(response.body)
      ensure_success!(response, payload)

      build_models(payload)
    end

    def build_connection
      Faraday.new(url: configuration.base_url) do |builder|
        builder.options.timeout = configuration.timeout if configuration.timeout
        builder.headers["Accept"] = "application/json"
        builder.adapter Faraday.default_adapter
      end
    end

    def request
      yield
    rescue Faraday::TimeoutError, Faraday::ConnectionFailed, Faraday::SSLError => e
      raise TransportCanada::ConnectionError.new("Unable to reach Transport Canada: #{e.message}", original: e)
    end

    def parse_body(body)
      return {} if body.nil? || body.strip.empty?

      JSON.parse(body)
    rescue JSON::ParserError => e
      raise TransportCanada::Error, "Received an invalid JSON response: #{e.message}"
    end

    def ensure_success!(response, parsed_body)
      return if response.success?

      message = extract_error_message(parsed_body) || "Transport Canada API request failed"
      raise TransportCanada::ApiError.new(message, status: response.status, body: response.body, response: response)
    end

    def extract_error_message(parsed_body)
      return unless parsed_body.is_a?(Hash)

      parsed_body["message"] || parsed_body["Message"]
    end

    def build_models(parsed_body)
      records = extract_records(parsed_body)
      records.map { |record| TransportCanada::Models::Recall.new(record) }
    end

    def extract_records(parsed_body)
      case parsed_body
      when Array
        parsed_body
      when Hash
        parsed_body["results"] || parsed_body["Results"] || []
      else
        []
      end
    end

    def cacheable?(store)
      store&.respond_to?(:fetch)
    end

    def fetch_with_cache(store, key, expires_in, &block)
      options = {}
      options[:expires_in] = expires_in if expires_in
      store.fetch(key, **options, &block)
    end

    def cache_key_for(vin)
      "transport_canada:recalls:#{vin.to_s.upcase}"
    end
  end
end
