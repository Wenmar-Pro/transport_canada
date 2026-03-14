# frozen_string_literal: true

require "faraday"
require "json"

require_relative "transport_canada/version"
require_relative "transport_canada/configuration"
require_relative "transport_canada/errors"
require_relative "transport_canada/models/recall"
require_relative "transport_canada/client"
require_relative "transport_canada/railtie" if defined?(Rails::Railtie)

module TransportCanada
  class << self
    # @return [TransportCanada::Configuration]
    def configuration
      @configuration ||= Configuration.new
    end

    # Configure the global TransportCanada settings.
    #
    # @yieldparam config [TransportCanada::Configuration]
    def configure
      yield(configuration)
      reset_client
    end

    # Reset the global configuration back to defaults.
    def reset_configuration
      @configuration = Configuration.new
      reset_client
    end

    # Lazily build the default client instance for convenience.
    #
    # @return [TransportCanada::Client]
    def client
      @client ||= Client.new(configuration: configuration)
    end

    # Fetch recalls for the provided VIN using the global client.
    #
    # @param vin [String]
    # @param cache [Boolean] whether to read/write through the configured cache
    # @param cache_store [#fetch, nil]
    # @param expires_in [Integer, nil]
    def get_recalls(vin, cache: true, cache_store: nil, expires_in: nil)
      client.get_recalls(vin, cache: cache, cache_store: cache_store, expires_in: expires_in)
    end

    private

    def reset_client
      @client = nil
    end
  end
end
