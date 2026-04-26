# Changelog

All notable changes to the Tuseme Ruby SDK will be documented in this file.

## [1.0.0] - 2026-04-25

### Added
- Initial release of the Tuseme Ruby SDK.
- `Tuseme::Client` with automatic authentication and token refresh.
- `messages.send()` — send SMS to one or more recipients.
- `messages.get()` — check delivery status of a message.
- `messages.list()` — list sent messages with pagination.
- Built-in retry logic with exponential backoff.
- Error classes: `AuthenticationError`, `ValidationError`, `RateLimitError`, `ServerError`.
- Ruby 3.0+ with `net/http` transport (zero dependencies).
