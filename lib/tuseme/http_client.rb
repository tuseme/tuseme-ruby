# frozen_string_literal: true

require "net/http"
require "uri"
require "json"

module Tuseme
  class HttpClient
    DEFAULT_BASE_URL = "https://api.tuseme.co.ke/api/v1"
    DEFAULT_TIMEOUT  = 30
    MAX_RETRIES      = 3

    def initialize(api_key:, api_secret:, base_url: DEFAULT_BASE_URL, timeout: DEFAULT_TIMEOUT, max_retries: MAX_RETRIES)
      @api_key     = api_key
      @api_secret  = api_secret
      @base_url    = base_url.chomp("/")
      @timeout     = timeout
      @max_retries = max_retries
      @access_token = nil
      @token_expires_at = Time.at(0)
    end

    attr_reader :api_key

    def request(method, path, body: nil, params: nil)
      ensure_auth

      last_error = nil
      @max_retries.times do |attempt|
        begin
          url = "#{@base_url}#{path}"
          url += "?#{URI.encode_www_form(params)}" if params

          response = execute(method, url, body, with_auth: true)
          return response
        rescue ServerError, RateLimitError => e
          last_error = e
          sleep(0.5 * (2**attempt)) if attempt < @max_retries - 1
        rescue AuthenticationError => e
          if attempt.zero?
            @access_token = nil
            ensure_auth
          else
            raise
          end
        end
      end
      raise last_error
    end

    private

    def authenticate
      url = "#{@base_url}/auth/login"
      body = { api_key: @api_key, api_secret: @api_secret }
      data = execute("POST", url, body, with_auth: false)

      unless data["access_token"]
        raise AuthenticationError.new("Invalid credentials", status_code: 401)
      end

      @access_token = data["access_token"]
      @token_expires_at = Time.now + (data["expires_in"] || 3600) - 60
    end

    def ensure_auth
      authenticate if @access_token.nil? || Time.now >= @token_expires_at
    end

    def execute(method, url, body, with_auth:)
      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = @timeout
      http.read_timeout = @timeout

      req = case method.upcase
            when "GET"    then Net::HTTP::Get.new(uri.request_uri)
            when "POST"   then Net::HTTP::Post.new(uri.request_uri)
            when "PUT"    then Net::HTTP::Put.new(uri.request_uri)
            when "DELETE" then Net::HTTP::Delete.new(uri.request_uri)
            else Net::HTTP::Get.new(uri.request_uri)
            end

      req["Content-Type"] = "application/json"
      req["User-Agent"]   = "tuseme-ruby/#{VERSION}"
      req["Authorization"] = "Bearer #{@access_token}" if with_auth && @access_token
      req.body = body.to_json if body

      resp = http.request(req)
      data = JSON.parse(resp.body) rescue { "raw" => resp.body }

      case resp.code.to_i
      when 200..299 then data
      when 401 then raise AuthenticationError.new(data["detail"] || "Auth failed", status_code: 401, response: data)
      when 400 then raise ValidationError.new("Validation error: #{data["detail"] || data}", status_code: 400, response: data)
      when 429 then raise RateLimitError.new("Rate limited", retry_after: resp["Retry-After"]&.to_i, status_code: 429)
      when 500..599 then raise ServerError.new("Server error: #{resp.code}", status_code: resp.code.to_i, response: data)
      else raise TusemeError.new("API error: #{resp.code}", status_code: resp.code.to_i, response: data)
      end
    end
  end
end
