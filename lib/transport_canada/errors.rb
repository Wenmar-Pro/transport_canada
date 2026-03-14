# frozen_string_literal: true

module TransportCanada
  # Base error class for all Transport Canada errors.
  class Error < StandardError; end

  # Raised when the Transport Canada API responds with an error status.
  class ApiError < Error
    attr_reader :status, :body, :response

    # @param message [String]
    # @param status [Integer]
    # @param body [String]
    # @param response [Faraday::Response, nil]
    def initialize(message, status:, body:, response: nil)
      super(message)
      @status = status
      @body = body
      @response = response
    end
  end

  # Raised when Faraday cannot establish a connection or times out.
  class ConnectionError < Error
    attr_reader :original

    def initialize(message, original: nil)
      super(message)
      @original = original
    end
  end
end
