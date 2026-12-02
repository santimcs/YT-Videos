ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../Gemfile', __dir__)

require 'logger' # Ensure stdlib Logger is loaded before ActiveSupport (Rails 6.1 + concurrent-ruby 1.3.5+)

# Load local .env file (without overriding existing ENV vars) outside test mode.
unless ENV['RAILS_ENV'] == 'test'
  env_file = File.expand_path('../.env', __dir__)
  if File.exist?(env_file)
    File.readlines(env_file, chomp: true).each do |line|
      stripped = line.strip
      next if stripped.empty? || stripped.start_with?('#')

      key, value = stripped.split('=', 2)
      next if key.nil? || value.nil?

      key = key.strip
      value = value.strip.gsub(/\A(['"])(.*)\1\z/, '\2')
      ENV[key] ||= value
    end
  end
end

ENV['PORT'] ||= '4444'

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
