# frozen_string_literal: true

require "gaskit"

require_relative "metered/version"
require_relative "metered/configuration"
require_relative "metered/metrics"
require_relative "metered/hooks"

module Gaskit
  # Prometheus instrumentation for Gaskit operations and flows.
  #
  # @example Basic setup
  #   Gaskit::Metered.configure do |config|
  #     config.prefix = "myapp"
  #     config.default_labels = { env: "production" }
  #   end
  #
  #   Gaskit::Metered.install!
  #
  # @example With Rack middleware
  #   require "gaskit/metered/middleware"
  #   use Gaskit::Metered::Middleware
  module Metered
    class << self
      # @return [Gaskit::Metered::Configuration]
      def configuration
        @configuration ||= Configuration.new
      end

      # Yields the configuration for modification.
      #
      # @yield [config] The configuration instance
      # @yieldparam config [Gaskit::Metered::Configuration]
      # @return [void]
      def configure
        yield(configuration) if block_given?
      end

      # Registers Prometheus metrics and installs Gaskit hooks.
      #
      # This should be called once during application boot, after {.configure}.
      # Operations and flows must opt in via `use_hooks :metered` (operations)
      # or `use_hooks :metered_flow` (flows), or use `use_hooks` with no args
      # to enable all hooks.
      #
      # @return [void]
      def install!
        Metrics.register!(configuration)
        Hooks.register!(configuration)
      end

      # Resets configuration, metrics, and hooks. Primarily for testing.
      #
      # @return [void]
      def reset!
        @configuration = Configuration.new
        Metrics.reset!
      end
    end
  end
end
