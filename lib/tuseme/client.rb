# frozen_string_literal: true

module Tuseme
  class Client
    attr_reader :messages

    # Create a new Tuseme API client.
    #
    # @param api_key [String] Your API Key
    # @param api_secret [String] Your API Secret
    # @param base_url [String] API base URL
    # @param timeout [Integer] Request timeout in seconds
    # @param max_retries [Integer] Max retry attempts
    def initialize(api_key:, api_secret:, base_url: HttpClient::DEFAULT_BASE_URL,
                   timeout: HttpClient::DEFAULT_TIMEOUT, max_retries: HttpClient::MAX_RETRIES)
      raise ArgumentError, "api_key is required" if api_key.nil? || api_key.empty?
      raise ArgumentError, "api_secret is required" if api_secret.nil? || api_secret.empty?

      http = HttpClient.new(
        api_key: api_key,
        api_secret: api_secret,
        base_url: base_url,
        timeout: timeout,
        max_retries: max_retries,
      )
      @messages = Messages.new(http)
      @api_key = api_key
    end

    def sandbox?
      @api_key.start_with?("tk_test_")
    end

    def production?
      @api_key.start_with?("tk_live_")
    end
  end
end
