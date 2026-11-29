# Configure Rails Environment
ENV["RAILS_ENV"] = "test"
ENV["GITHUB_APP_ID"] = "1234"
ENV["GITHUB_APP_SECRET"] = "1234"
ENV["ORGANIZATION_LOGIN"] = "my_org"

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [File.expand_path("../test/dummy/db/migrate", __dir__)]
ActiveRecord::Migrator.migrations_paths << File.expand_path("../db/migrate", __dir__)
require "rails/test_help"

# Rails 8+ loads routes lazily on the first request. Devise sets OmniAuth's
# path_prefix while drawing routes, so without this the first request to
# /users/auth/github misses the OmniAuth middleware and returns a 404.
Rails.application.reload_routes_unless_loaded if Rails.application.respond_to?(:reload_routes_unless_loaded)

# Load fixtures from the engine
if ActiveSupport::TestCase.respond_to?(:fixture_path=)
  ActiveSupport::TestCase.fixture_path = File.expand_path("fixtures", __dir__)
  ActionDispatch::IntegrationTest.fixture_path = ActiveSupport::TestCase.fixture_path
  ActiveSupport::TestCase.file_fixture_path = ActiveSupport::TestCase.fixture_path + "/files"
  ActiveSupport::TestCase.fixtures :all
end
