# TransportCanada

`TransportCanada` is a tiny Ruby client for the Transport Canada Vehicle Recall Database. It wraps the JSON API with a pleasant configuration story, rich error objects, and POROs that expose recall fields as Ruby methods.

## Installation

Add the gem to your application:

```bash
bundle add transport_canada
```

Or install manually:

```bash
gem install transport_canada
```

## Configuration

Configure the global default connection once during boot. You can override the base URL or tweak timeout values (defaults to 10 seconds):

```ruby
TransportCanada.configure do |config|
  config.base_url = "https://data.tc.gc.ca/v1.3/api/eng/vehicle-recall-database"
  config.timeout = 8
  config.cache_store = Rails.cache if defined?(Rails)
  config.cache_expires_in = 12.hours
end
```

## Usage

Create a client and request recall data for a VIN. The `summary`, `recall_number`, and every other key in the payload can be accessed as standard Ruby methods.

```ruby
client = TransportCanada::Client.new
recalls = client.get_recalls(vin)

recalls.each do |recall|
  puts "##{recall.recall_number} – #{recall.summary}"
end
```

> **Tip:** Transport Canada's API is slow and rate-limited. `TransportCanada::Client` has first-class caching support—simply assign a cache implementation (e.g., `Rails.cache`) via configuration and every lookup will be memoized for the configured TTL (default 24 hours). All requests automatically append `?format=json` so you never fall back to XML.

### Rails Setup

The gem ships with a Railtie that hooks into `config.transport_canada`. Drop the following into `config/application.rb` or `config/environments/*.rb` and the initializer will wire everything together:

```ruby
module YourApp
  class Application < Rails::Application
    config.transport_canada.timeout = 5
    config.transport_canada.cache_store = Rails.cache
    config.transport_canada.cache_expires_in = 24.hours
  end
end
```

Prefer an explicit initializer? You can still call `TransportCanada.configure` manually. Either way, once Rails boots you can reach for the helper method anywhere:

```ruby
# app/services/vehicle_recall_lookup.rb
class VehicleRecallLookup
  def initialize(vin, client: TransportCanada.client)
    @vin = vin
    @client = client
  end

  def recalls
    @client.get_recalls(@vin)
  end
end

# Somewhere in a controller or background job
recalls = TransportCanada.get_recalls(params[:vin])
```

## Development & Testing

Run the setup script and the test suite:

```bash
bin/setup
bundle exec rspec
```

Specs are powered by RSpec, WebMock, and VCR. New HTTP interactions should be recorded into `spec/cassettes`. If you update the API contract, delete the relevant cassette and re-run the spec to capture a fresh copy.

Use `bin/console` for an interactive session with the gem loaded, or `bundle exec rake release` to push a new version to RubyGems once you have updated `TransportCanada::VERSION`.
