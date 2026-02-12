ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "devise/jwt/test_helpers"

# Minitest 6 calls run(klass, method_name, reporter); Rails 8 LineFiltering expected (reporter, options). Forward to Minitest.
module Rails
  module LineFiltering
    def run(klass, method_name, reporter)
      Minitest::Runnable.run(klass, method_name, reporter)
    end
  end
end

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)
    fixtures :all

    def jwt_headers(user)
      headers = { "Content-Type" => "application/json" }
      Devise::JWT::TestHelpers.auth_headers(headers, user)
    end
  end
end
