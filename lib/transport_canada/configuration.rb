# frozen_string_literal: true

module TransportCanada
  # Stores gem-wide configuration.
  class Configuration
    DEFAULT_BASE_URL = "https://data.tc.gc.ca/v1.3/api/eng/vehicle-recall-database"
    DEFAULT_TIMEOUT = 10
    DEFAULT_CACHE_EXPIRES_IN = 24 * 60 * 60 # 24 hours

    attr_accessor :base_url, :timeout, :cache_store, :cache_expires_in

    def initialize
      @base_url = DEFAULT_BASE_URL
      @timeout = DEFAULT_TIMEOUT
      @cache_store = nil
      @cache_expires_in = DEFAULT_CACHE_EXPIRES_IN
    end
  end
end
