# frozen_string_literal: true

module Tuseme
  class TusemeError < StandardError
    attr_reader :status_code, :response

    def initialize(message, status_code: nil, response: nil)
      super(message)
      @status_code = status_code
      @response = response
    end
  end

  class AuthenticationError < TusemeError; end
  class ValidationError < TusemeError; end
  class RateLimitError < TusemeError
    attr_reader :retry_after

    def initialize(message, retry_after: nil, **kwargs)
      super(message, **kwargs)
      @retry_after = retry_after
    end
  end
  class ServerError < TusemeError; end
end
