Rails.application.configure do
  config.eager_load = ENV["CI"].present?
  config.secret_key_base = "test-only-zoat-ownership-secret-key-base"
  config.action_controller.allow_forgery_protection = false
  config.active_support.deprecation = :stderr
end
