ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

require "minitest/autorun"
require "mocha/minitest"

Minitest::Reporters.use!(
  Minitest::Reporters::DefaultReporter.new(color: true),
  ENV,
  Minitest.backtrace_filter
)

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    fixtures :all

    Shoulda::Matchers.configure do |config|
      config.integrate do |with|
        with.test_framework :minitest
        with.library :rails
      end
    end
  end
end

class ActionDispatch::IntegrationTest
  def sign_in(user)
    post session_url, params: { email: user.email, password: "password" }
  end
end
