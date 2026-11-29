require "test_helper"
require "capybara/rails"
require "capybara/selenium/driver"

# Workaround for Chrome 158, which rejects the "*" origin that Capybara uses
# in ChromeDriver#reset! (Storage.clearDataForOrigin). Clears cookies for all
# origins and other storage only for the app server's origin.
# https://github.com/teamcapybara/capybara/issues/2865
module ClearStorageWithoutWildcardOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    types = params[:storageTypes].to_s.split(",")
    super("Network.clearBrowserCookies") if types.delete("cookies")

    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin: origin, storageTypes: types.join(","))) if origin && types.any?
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageWithoutWildcardOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400]
end