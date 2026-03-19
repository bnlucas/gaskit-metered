# frozen_string_literal: true

require "prometheus/client/formats/text"

module Gaskit
  module Metered
    # Rack middleware that exposes a `/metrics` endpoint for Prometheus scraping.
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
      end

      def call(env)
        if env["PATH_INFO"] == @path && env["REQUEST_METHOD"] == "GET"
          body = Prometheus::Client::Formats::Text.marshal(@registry)
          [200, { "content-type" => CONTENT_TYPE }, [body]]
        else
          @app.call(env)
        end
      end
    end
  end
end
