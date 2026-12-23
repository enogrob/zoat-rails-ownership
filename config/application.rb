require_relative "boot"
require "rails"
require "active_record/railtie"
require "action_controller/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module ZoatOwnership
  class Application < Rails::Application
    config.load_defaults 8.0
    config.api_only = true
    config.filter_parameters += [:authorization, :token, :token_digest]
  end
end
