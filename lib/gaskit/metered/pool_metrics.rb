# frozen_string_literal: true

require "prometheus/client"

module Gaskit
  module Metered
    # Tracks ActiveRecord connection pool gauges.
    # Refreshed on each /metrics scrape via collect callbacks.
    #
    # @example
    #   Gaskit::Metered.configure do |config|
    #     config.track_pools = true
    #   end
    module PoolMetrics
      class << self
        attr_reader :pool_size, :pool_active, :pool_idle, :pool_waiting

        def register!(config)
          registry = config.registry

          @pool_size = registry.gauge(
            config.metric_name("db_pool_size"),
            docstring: "Database connection pool size.",
            labels: config.default_labels.keys
          )

          @pool_active = registry.gauge(
            config.metric_name("db_pool_active"),
            docstring: "Active (checked out) database connections.",
            labels: config.default_labels.keys
          )

          @pool_idle = registry.gauge(
            config.metric_name("db_pool_idle"),
            docstring: "Idle database connections.",
            labels: config.default_labels.keys
          )

          @pool_waiting = registry.gauge(
            config.metric_name("db_pool_waiting"),
            docstring: "Threads waiting for a database connection.",
            labels: config.default_labels.keys
          )
        end

        def collect!
          return unless pool_size && defined?(ActiveRecord::Base)

          pool = ActiveRecord::Base.connection_pool
          stat = pool.stat
          labels = Gaskit::Metered.configuration.default_labels

          pool_size.set(stat[:size], labels: labels)
          pool_active.set(stat[:busy], labels: labels)
          pool_idle.set(stat[:idle], labels: labels)
          pool_waiting.set(stat[:waiting], labels: labels)
        rescue => e
          # Swallow
        end

        def reset!
          @pool_size = nil
          @pool_active = nil
          @pool_idle = nil
          @pool_waiting = nil
        end
      end
    end
  end
end
