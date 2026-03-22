# frozen_string_literal: true

require "prometheus/client"

module Gaskit
  module Metered
    # Tracks Sidekiq queue depth and latency as Prometheus gauges.
    # Refreshed on each /metrics scrape via collect callbacks.
    #
    # @example
    #   Gaskit::Metered.configure do |config|
    #     config.track_sidekiq = true
    #   end
    module SidekiqMetrics
      class << self
        attr_reader :queue_size, :queue_latency

        def register!(config)
          registry = config.registry

          @queue_size = registry.gauge(
            config.metric_name("sidekiq_queue_size"),
            docstring: "Number of jobs in Sidekiq queue.",
            labels: [:queue, *config.default_labels.keys]
          )

          @queue_latency = registry.gauge(
            config.metric_name("sidekiq_queue_latency_seconds"),
            docstring: "Sidekiq queue latency in seconds (age of oldest job).",
            labels: [:queue, *config.default_labels.keys]
          )
        end

        def collect!
          return unless queue_size && defined?(Sidekiq::Queue)

          labels = Gaskit::Metered.configuration.default_labels

          Sidekiq::Queue.all.each do |q|
            queue_size.set(q.size, labels: { queue: q.name, **labels })
            queue_latency.set(q.latency, labels: { queue: q.name, **labels })
          end
        rescue => e
          # Swallow
        end

        def reset!
          @queue_size = nil
          @queue_latency = nil
        end
      end
    end
  end
end
