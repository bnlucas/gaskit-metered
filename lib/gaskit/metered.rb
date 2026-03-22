# frozen_string_literal: true

require "gaskit"

require_relative "metered/version"
require_relative "metered/configuration"
require_relative "metered/metrics"
require_relative "metered/hooks"
require_relative "metered/request_metrics"
require_relative "metered/table_metrics"
require_relative "metered/pool_metrics"
require_relative "metered/sidekiq_metrics"

module Gaskit
  # Prometheus instrumentation for Gaskit operations and flows.
  #
  # @example Basic setup
  #   Gaskit::Metered.configure do |config|
  #     config.prefix = "myapp"
  #     config.default_labels = { env: "production" }
  #     config.track_requests = true
  #     config.track_pools = true
  #     config.track_sidekiq = true
  #   end
  #
  #   Gaskit::Metered.install!
  #
  # @example Track table row counts
  #   Gaskit::Metered.track_table "refresh_tokens", RefreshToken,
  #     active: -> { where(deleted_at: nil) },
  #     soft_deleted: -> { where.not(deleted_at: nil) }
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
      #
      # @return [void]
      def install!
        config = configuration

        Metrics.register!(config)
        Hooks.register!(config)

        RequestMetrics.register!(config) if config.track_requests
        PoolMetrics.register!(config) if config.track_pools
        SidekiqMetrics.register!(config) if config.track_sidekiq

        # Register collect callbacks for scrape-time gauges
        collect_callbacks << -> { PoolMetrics.collect! } if config.track_pools
        collect_callbacks << -> { SidekiqMetrics.collect! } if config.track_sidekiq
        collect_callbacks << -> { TableMetrics.collect! }
      end

      # Register a table for row count tracking.
      #
      # @param name [String] Metric suffix (e.g. "refresh_tokens")
      # @param model [Class] ActiveRecord model class
      # @param states [Hash<Symbol, Proc>] Named scopes to count
      # @return [void]
      def track_table(name, model, **states)
        TableMetrics.register!(configuration, name: name, model: model, states: states)
      end

      # Callbacks invoked before marshalling /metrics response.
      #
      # @return [Array<Proc>]
      def collect_callbacks
        @collect_callbacks ||= []
      end

      # Resets configuration, metrics, and hooks. Primarily for testing.
      #
      # @return [void]
      def reset!
        @configuration = Configuration.new
        @collect_callbacks = []
        Metrics.reset!
        RequestMetrics.reset!
        TableMetrics.reset!
        PoolMetrics.reset!
        SidekiqMetrics.reset!
      end
    end
  end
end
