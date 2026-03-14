# frozen_string_literal: true

require_relative "lib/transport_canada/version"

Gem::Specification.new do |spec|
  spec.name          = "transport_canada"
  spec.version       = TransportCanada::VERSION
  spec.authors       = ["Ben D'Angelo"]
  spec.email         = ["ben@bendangelo.me"]

  spec.summary       = "A Ruby client for the Transport Canada Vehicle Recalls Database API."
  spec.description   = "Fetches safety recall information for vehicles in the Canadian market using VINs."
  spec.homepage      = "https://github.com/Wenmar-Pro/transport_canada"
  spec.license       = "Apache-2.0"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  # Runtime Dependencies
  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "json", ">= 2.0"

  # Development Dependencies
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "vcr", "~> 6.0"
  spec.add_development_dependency "webmock", "~> 3.0"
end
