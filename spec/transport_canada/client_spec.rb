# frozen_string_literal: true

require "spec_helper"

RSpec.describe TransportCanada::Client do
  subject(:client) { described_class.new }

  describe "#get_recalls" do
    let(:vin) { "1G6DM57N540123456" }

    it "returns structured recall data", :aggregate_failures do
      recalls = VCR.use_cassette("transport_canada/client/get_recalls_success") do
        client.get_recalls(vin)
      end

      expect(recalls).not_to be_empty
      first = recalls.first

      expect(first).to be_a(TransportCanada::Models::Recall)
      expect(first.summary).to eq("Possible fuel system leak may cause fire risk")
      expect(first["recall_number"]).to eq("2023-123")
    end

    it "raises an ApiError when the API responds with an error" do
      stub_request(:get, %r{/recall/vin/badvin}).to_return(
        status: 500,
        headers: { "Content-Type" => "application/json" },
        body: { message: "not found" }.to_json
      )

      expect { client.get_recalls("badvin") }.to raise_error(TransportCanada::ApiError)
    end

    it "raises a ConnectionError when the API cannot be reached" do
      stub_request(:get, %r{/recall/vin/timeout}).to_timeout

      expect { client.get_recalls("timeout") }.to raise_error(TransportCanada::ConnectionError)
    end

    context "when a cache store is configured" do
      let(:store) do
        Class.new do
          attr_reader :writes

          def initialize
            @data = {}
            @writes = 0
          end

          def fetch(key, expires_in: nil)
            return @data[key] if @data.key?(key)

            @writes += 1
            @data[key] = yield
          end
        end.new
      end

      let(:configuration) do
        TransportCanada::Configuration.new.tap do |config|
          config.cache_store = store
        end
      end

      let(:client) { described_class.new(configuration: configuration) }

      it "memoizes responses in the cache" do
        stub = stub_request(:get, %r{/recall/vin/CACHEVIN}).to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: { results: [{ summary: "Cached" }] }.to_json
        )

        first = client.get_recalls("CACHEVIN")
        second = client.get_recalls("CACHEVIN")

        expect(first.first.summary).to eq("Cached")
        expect(second.first.summary).to eq("Cached")
        expect(stub).to have_been_requested.once
        expect(store.writes).to eq(1)
      end

      it "allows per-call cache disabling" do
        stub_request(:get, %r{/recall/vin/BYPASS}).to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: { results: [{ summary: "Fresh" }] }.to_json
        )

        client.get_recalls("BYPASS", cache: false)
        client.get_recalls("BYPASS", cache: false)

        expect(a_request(:get, %r{/recall/vin/BYPASS})).to have_been_made.twice
        expect(store.writes).to eq(0)
      end
    end
  end
end
