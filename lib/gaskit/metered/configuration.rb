# frozen_string_literal: true

require "prometheus/client"

module Gaskit
  module Metered
    # Configuration for Gaskit::Metered.
    #
    # @example
    #   Gaskit::Metered.configure do |config|
    #     config.prefix = "myapp"
    #     config.default_labels = { env: "production" }
    #     config.buckets = [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10]
    #     config.track_requests = true
    #     config.track_pools = true
    #     config.track_sidekiq = true
    #   end
    class Configuration
      # @return [String] Metric name prefix (e.g. "myapp" produces "myapp_gaskit_operation_duration_seconds")
      attr_accessor :prefix

      # @return [Hash<Symbol, String>] Labels applied to every metric
      attr_accessor :default_labels

      # @return [Array<Float>] Histogram bucket boundaries in seconds
      attr_accessor :buckets

      # @return [Prometheus::Client::Registry] Prometheus registry to use
      attr_accessor :registry

      # @return [Boolean] Whether to track per-step metrics for flows
      attr_accessor :track_flow_steps

      # @return [Boolean] Whether to track HTTP request duration and count
      attr_accessor :track_requests

      # @return [Boolean] Whether to track database connection pool gauges
      attr_accessor :track_pools

      # @return [Boolean] Whether to track Sidekiq queue depth and latency
      attr_accessor :track_sidekiq

      # Default histogram buckets tuned for typical operation durations.
      DEFAULT_BUCKETS = [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10].freeze

      def initialize
        @prefix = nil
        @default_labels = {}
        @buckets = DEFAULT_BUCKETS
        @registry = Prometheus::Client.registry
        @track_flow_steps = true
        @track_requests = false
        @track_pools = false
        @track_sidekiq = false
      end

      # Builds a metric name with optional prefix.
      #
      # @param name [String, Symbol] The base metric name
      # @return [Symbol] The fully qualified metric name
      def metric_name(name)
        parts = ["gaskit", name.to_s]
        parts.unshift(prefix) if prefix && !prefix.empty?
        parts.join("_").to_sym
      end
    end
  end
end
