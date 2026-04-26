# frozen_string_literal: true

module Tuseme
  class Messages
    def initialize(http)
      @http = http
    end

    # Send an SMS to one or more recipients.
    #
    # @param content [String] Message body
    # @param recipients [Array<Hash>] Recipients with :msisdn and optional :name
    # @param sender_id [String] Sender ID (default: TUSEME-LTD)
    # @param type [String] "transactional" or "promotional"
    # @param priority [String] "HIGH", "MEDIUM", or "LOW"
    # @param metadata [Hash] Custom key-value pairs
    # @return [Hash] Response with message_id, batch_id, status, etc.
    def send(content:, recipients: nil, sender_id: "TUSEME-LTD", type: "promotional",
             priority: "MEDIUM", metadata: nil, group_ids: nil, contact_ids: nil,
             scheduled_for: nil, timezone: "Africa/Nairobi")
      payload = {
        content: content,
        sender_id: sender_id,
        type: type,
        priority: priority,
      }
      payload[:recipients]   = recipients   if recipients
      payload[:group_ids]    = group_ids    if group_ids
      payload[:contact_ids]  = contact_ids  if contact_ids
      payload[:metadata]     = metadata     if metadata
      if scheduled_for
        payload[:scheduled_for] = scheduled_for
        payload[:timezone]      = timezone
      end

      @http.request("POST", "/messages/send", body: payload)
    end

    # Get delivery status for a message.
    # @param message_id [String]
    # @return [Hash]
    def get(message_id)
      @http.request("GET", "/messages/#{message_id}")
    end

    # List sent messages with pagination.
    # @param page [Integer]
    # @param page_size [Integer]
    # @param status [String, nil]
    # @return [Hash]
    def list(page: 1, page_size: 20, status: nil, date_from: nil, date_to: nil)
      params = { page: page, page_size: page_size }
      params[:status]    = status    if status
      params[:date_from] = date_from if date_from
      params[:date_to]   = date_to   if date_to

      @http.request("GET", "/messages", params: params)
    end
  end
end
