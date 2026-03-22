# frozen_string_literal: true

require "prometheus/client/formats/text"

module Gaskit
  module Metered
    # Rack middleware that exposes a `/metrics` endpoint for Prometheus scraping
    # and optionally tracks HTTP request metrics (duration, count).
    #
    # @example
    #   use Gaskit::Metered::Middleware
    #
    # @example With custom path
    #   use Gaskit::Metered::Middleware, path: "/-/metrics"
    class Middleware
      CONTENT_TYPE = "text/plain; version=0.0.4; charset=utf-8"

      # @param app [#call] The Rack application
      # @param path [String] The path to serve metrics on (default: "/metrics")
      # @param registry [Prometheus::Client::Registry, nil] Override the registry (defaults to configured)
      def initialize(app, path: "/metrics", registry: nil)
        @app = app
        @path = path
        @registry = registry || Gaskit::Metered.configuration.registry
        @config = Gaskit::Metered.configuration
        @collect_callbacks = Gaskit::Metered.collect_callbacks
      end

      def call(env)
        if env["PATH_INFO"] == @path && env["REQUEST_METHOD"] == "GET"
          @collect_callbacks.each(&:call)
          body = Prometheus::Client::Formats::Text.marshal(@registry)
          return [200, { "content-type" => CONTENT_TYPE }, [body]]
        end

        return @app.call(env) unless track_requests?

        start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        status, headers, body = @app.call(env)
        duration = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start

        record_request(env, status, duration)

        [status, headers, body]
      end

      private

      def track_requests?
        RequestMetrics.request_duration && RequestMetrics.requests_total
      end

      def record_request(env, status, duration)
        labels = {
          method: env["REQUEST_METHOD"],
          path: RequestMetrics.normalize_path(env["PATH_INFO"]),
          status: status.to_s,
          **@config.default_labels
        }

        RequestMetrics.request_duration.observe(duration, labels: labels)
        RequestMetrics.requests_total.increment(labels: labels)
      rescue => e
        # Never fail a request due to metrics
      end
    end
  end
end
