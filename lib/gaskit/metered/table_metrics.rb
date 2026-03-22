# frozen_string_literal: true

require "prometheus/client"

module Gaskit
  module Metered
    # Tracks ActiveRecord table row counts as Prometheus gauges.
    # Counts are refreshed on each /metrics scrape via collect callbacks.
    #
    # @example
    #   Gaskit::Metered.track_table "refresh_tokens", RefreshToken,
    #     active: -> { where(deleted_at: nil) },
    #     soft_deleted: -> { where.not(deleted_at: nil) }
    module TableMetrics
      class << self
        def tracked_tables
          @tracked_tables ||= []
        end

        def register!(config, name:, model:, states:)
          registry = config.registry
          metric_name = config.metric_name("table_#{name}_total")

          gauge = registry.gauge(
            metric_name,
            docstring: "Row count for #{name} table by state.",
            labels: [:state, *config.default_labels.keys]
          )

          tracked_tables << { gauge: gauge, model: model, states: states, config: config }
        end

        def collect!
          tracked_tables.each do |entry|
            entry[:states].each do |state, scope|
              count = entry[:model].instance_exec(&scope).count
              entry[:gauge].set(count, labels: { state: state.to_s, **entry[:config].default_labels })
            end
          rescue => e
            # Swallow — never break metrics scrape due to DB issues
          end
        end

        def reset!
          @tracked_tables = []
        end
      end
    end
  end
end
