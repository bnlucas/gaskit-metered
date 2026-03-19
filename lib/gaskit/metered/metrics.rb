# frozen_string_literal: true

require "prometheus/client"

module Gaskit
  module Metered
    # Registers and holds references to Prometheus metric objects.
    #
    # Metrics are lazily registered on first call to {.register!} and cached
    # for the lifetime of the process.
    class Metrics
      class << self
        # @return [Prometheus::Client::Histogram, nil]
        attr_reader :operation_duration

        # @return [Prometheus::Client::Counter, nil]
        attr_reader :operation_total

        # @return [Prometheus::Client::Counter, nil]
        attr_reader :operation_errors

        # @return [Prometheus::Client::Histogram, nil]
        attr_reader :flow_duration

        # @return [Prometheus::Client::Counter, nil]
        attr_reader :flow_total

        # @return [Prometheus::Client::Histogram, nil]
        attr_reader :flow_step_duration

        # Registers all metrics with the given configuration.
        #
        # @param config [Gaskit::Metered::Configuration]
        # @return [void]
        def register!(config)
          registry = config.registry

          @operation_duration = registry.histogram(
            config.metric_name("operation_duration_seconds"),
            docstring: "Duration of Gaskit operation execution in seconds.",
            labels: [:operation, :status, *config.default_labels.keys],
            buckets: config.buckets
          )

          @operation_total = registry.counter(
            config.metric_name("operation_total"),
            docstring: "Total number of Gaskit operations executed.",
            labels: [:operation, :status, *config.default_labels.keys]
          )

          @operation_errors = registry.counter(
            config.metric_name("operation_errors_total"),
            docstring: "Total number of Gaskit operation errors and early exits.",
            labels: [:operation, :status, :exit_key, *config.default_labels.keys]
          )

          @flow_duration = registry.histogram(
            config.metric_name("flow_duration_seconds"),
            docstring: "Duration of Gaskit flow execution in seconds.",
            labels: [:flow, :status, *config.default_labels.keys],
            buckets: config.buckets
          )

          @flow_total = registry.counter(
            config.metric_name("flow_total"),
            docstring: "Total number of Gaskit flows executed.",
            labels: [:flow, :status, *config.default_labels.keys]
          )

          return unless config.track_flow_steps

          @flow_step_duration = registry.histogram(
            config.metric_name("flow_step_duration_seconds"),
            docstring: "Duration of individual Gaskit flow steps in seconds.",
            labels: [:flow, :step, :status, *config.default_labels.keys],
            buckets: config.buckets
          )
        end

        # Resets all metric references. Primarily for testing.
        #
        # @return [void]
        def reset!
          @operation_duration = nil
          @operation_total = nil
          @operation_errors = nil
          @flow_duration = nil
          @flow_total = nil
          @flow_step_duration = nil
        end
      end
    end
  end
end
