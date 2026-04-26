# Tuseme Ruby SDK

Official Ruby client for the [Tuseme SMS API](https://docs.tuseme.co.ke).

[![Gem Version](https://badge.fury.io/rb/tuseme.svg)](https://rubygems.org/gems/tuseme)
[![Ruby 3.0+](https://img.shields.io/badge/ruby-3.0+-red.svg)](https://www.ruby-lang.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## Installation

```bash
gem install tuseme
```

Or add to your Gemfile:

```ruby
gem 'tuseme'
```

## Quick Start

```ruby
require 'tuseme'

client = Tuseme::Client.new(
  api_key: 'tk_test_your_api_key',
  api_secret: 'sk_test_your_api_secret'
)

response = client.messages.send(
  content: 'Hello from Tuseme! Your OTP is 482910.',
  sender_id: 'TUSEME-LTD',
  recipients: [
    { msisdn: '+254712345678', name: 'John Doe' }
  ],
  type: 'transactional',
  priority: 'HIGH'
)

puts "Message ID: #{response['message_id']}"
puts "Status: #{response['status']}"
```

## Features

- **Zero dependencies** — uses built-in `net/http`
- **Automatic authentication** — tokens obtained and refreshed transparently
- **Built-in retries** — exponential backoff for transient failures
- **Ruby 3.0+** with YARD documentation

## Authentication

```ruby
# Sandbox credentials (for testing)
client = Tuseme::Client.new(api_key: 'tk_test_...', api_secret: 'sk_test_...')

# Production credentials
client = Tuseme::Client.new(api_key: 'tk_live_...', api_secret: 'sk_live_...')
```

The SDK will:
1. Automatically obtain an access token on the first request
2. Cache the token until it expires
3. Transparently refresh expired tokens

## Usage

### Send SMS

```ruby
# Single recipient
response = client.messages.send(
  content: 'Your verification code is 123456',
  sender_id: 'TUSEME-LTD',
  recipients: [{ msisdn: '+254712345678' }],
  type: 'transactional'
)

# Multiple recipients with metadata
response = client.messages.send(
  content: 'Flash sale! 50% off today only.',
  sender_id: 'TUSEME-LTD',
  recipients: [
    { msisdn: '+254712345678', name: 'Alice' },
    { msisdn: '+254798765432', name: 'Bob' }
  ],
  type: 'promotional',
  metadata: { campaign: 'flash_sale_q2' }
)
```

### Check Delivery Status

```ruby
status = client.messages.get('msg_a1b2c3d4...')
puts "Status: #{status['status']}"
puts "Delivered at: #{status['delivered_at']}"
```

### List Messages

```ruby
result = client.messages.list(page: 1, page_size: 20, status: 'delivered')
result['data'].each do |msg|
  puts "#{msg['recipient']}: #{msg['status']}"
end
```

## Error Handling

```ruby
begin
  response = client.messages.send(
    content: 'Hello!',
    recipients: [{ msisdn: '+254712345678' }]
  )
rescue Tuseme::AuthenticationError
  puts 'Invalid credentials — check your API key and secret'
rescue Tuseme::ValidationError => e
  puts "Bad request: #{e.message}"
rescue Tuseme::RateLimitError => e
  puts "Rate limited — retry after #{e.retry_after}s"
end
```

## Configuration

```ruby
client = Tuseme::Client.new(
  api_key: '...',
  api_secret: '...',
  base_url: 'https://api.tuseme.co.ke/api/v1',  # default
  timeout: 30,       # request timeout in seconds
  max_retries: 3     # automatic retries on failure
)
```

## License

MIT — see [LICENSE](LICENSE).
