# frozen_string_literal: true

require "prometheus/client"

module Gaskit
  module Metered
    # Rack middleware concern that tracks HTTP request metrics.
    # Wraps the existing Middleware to add request duration and count tracking.
    #
    # @example
    #   Gaskit::Metered.configure do |config|
    #     config.track_requests = true
    #   end
    module RequestMetrics
      class << self
        attr_reader :request_duration, :requests_total

        def register!(config)
          registry = config.registry

          @request_duration = registry.histogram(
            config.metric_name("http_request_duration_seconds"),
            docstring: "HTTP request duration in seconds.",
            labels: [:method, :path, :status, *config.default_labels.keys],
            buckets: config.buckets
          )

          @requests_total = registry.counter(
            config.metric_name("http_requests_total"),
            docstring: "Total HTTP requests.",
            labels: [:method, :path, :status, *config.default_labels.keys]
          )
        end

        def reset!
          @request_duration = nil
          @requests_total = nil
        end

        # Normalize path to avoid high-cardinality labels.
        # Replaces UUIDs and numeric IDs with :id placeholder.
        def normalize_path(path)
          path
            .gsub(%r{/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}}i, "/:id")
            .gsub(%r{/\d+}, "/:id")
        end
      end
    end
  end
end
