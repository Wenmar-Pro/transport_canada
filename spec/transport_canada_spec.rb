# frozen_string_literal: true

RSpec.describe TransportCanada do
  it "has a version number" do
    expect(TransportCanada::VERSION).not_to be nil
  end

  it "allows global configuration" do
    described_class.configure do |config|
      config.timeout = 5
    end

    expect(described_class.configuration.timeout).to eq(5)
  ensure
    described_class.reset_configuration
  end

  describe ".client" do
    it "memoizes a default client" do
      described_class.reset_configuration
      first = described_class.client
      second = described_class.client

      expect(first).to be(second)
    ensure
      described_class.reset_configuration
    end
  end

  describe ".get_recalls" do
    it "delegates to the memoized client" do
      fake_client = instance_double(TransportCanada::Client)
      allow(described_class).to receive(:client).and_return(fake_client)

      expect(fake_client).to receive(:get_recalls).with("SAMPLEVIN", cache: true, cache_store: nil, expires_in: nil)

      described_class.get_recalls("SAMPLEVIN")
    end
  end
end
