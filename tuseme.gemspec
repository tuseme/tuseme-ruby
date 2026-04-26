# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "tuseme"
  spec.version       = "1.0.0"
  spec.authors       = ["Tuseme"]
  spec.email         = ["dev@tuseme.co.ke"]
  spec.summary       = "Official Ruby SDK for the Tuseme SMS API"
  spec.description   = "Send SMS, check delivery status, and manage messages via the Tuseme API."
  spec.homepage      = "https://docs.tuseme.co.ke/sdks"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/tuseme/tuseme-ruby"
  spec.metadata["changelog_uri"]   = "https://github.com/tuseme/tuseme-ruby/blob/main/CHANGELOG.md"

  spec.files         = Dir["lib/**/*", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]
end
