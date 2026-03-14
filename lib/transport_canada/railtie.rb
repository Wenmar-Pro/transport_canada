# frozen_string_literal: true

require "rails/railtie"
require "active_support/ordered_options"

module TransportCanada
  # Integrates the gem with Rails applications.
  class Railtie < Rails::Railtie
    config.transport_canada = ActiveSupport::OrderedOptions.new

    initializer "transport_canada.configure" do |app|
      rails_config = app.config.transport_canada

      TransportCanada.configure do |config|
        override_from_options(config, rails_config, :base_url, :timeout, :cache_expires_in)

        if rails_config.key?(:cache_store)
          config.cache_store = rails_config.cache_store
        elsif config.cache_store.nil? && defined?(Rails.cache)
          config.cache_store = Rails.cache
        end
      end
    end

    private

    def override_from_options(config, options, *keys)
      keys.each do |key|
        next unless options.key?(key)

        config.public_send("#{key}=", options[key])
      end
    end
  end
end
