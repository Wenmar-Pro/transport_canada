# frozen_string_literal: true

module TransportCanada
  module Models
    # Lightweight wrapper that exposes API attributes as Ruby methods.
    class Recall
      def initialize(attributes = {})
        @attributes = normalize_keys(attributes)
      end

      # Access an attribute by key regardless of whether a symbol or string is used.
      def [](key)
        @attributes[key.to_s]
      end

      # Convert the recall into a hash of string keys.
      def to_h
        @attributes.dup
      end

      def method_missing(method_name, *args, &block)
        return @attributes[method_name.to_s] if args.empty? && block.nil? && @attributes.key?(method_name.to_s)

        super
      end

      def respond_to_missing?(method_name, include_private = false)
        @attributes.key?(method_name.to_s) || super
      end

      private

      def normalize_keys(hash)
        hash.each_with_object({}) do |(key, value), normalized|
          normalized[key.to_s] = value
        end
      end
    end
  end
end
