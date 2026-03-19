# frozen_string_literal: true

module Gaskit
  module Metered
    # Registers Gaskit hooks that emit Prometheus metrics for operations and flows.
    #
    # After hooks observe the final {Gaskit::OperationResult} or {Gaskit::FlowResult}
    # and record duration, counts, and error information.
    module Hooks
      class << self
        # Registers metered hooks with the Gaskit hook registry.
        #
        # @param config [Gaskit::Metered::Configuration]
        # @return [void]
        def register!(config)
          register_operation_hook!(config)
          register_flow_hook!(config)
        end

        private

        def register_operation_hook!(config)
          default_labels = config.default_labels

          Gaskit.hooks.register(:after, :metered) do |result|
            operation = self.class.name || "Anonymous"
            status = result.status.to_s
            duration = result.duration.to_f

            labels = { operation: operation, status: status, **default_labels }

            Metrics.operation_duration.observe(duration, labels: labels)
            Metrics.operation_total.increment(labels: labels)

            next unless result.failure?

            exit_key = result.early_exit? ? result.error.key.to_s : ""
            error_labels = { operation: operation, status: status, exit_key: exit_key, **default_labels }
            Metrics.operation_errors.increment(labels: error_labels)
          end
        end

        def register_flow_hook!(config)
          default_labels = config.default_labels
          track_steps = config.track_flow_steps

          Gaskit.hooks.register(:after, :metered_flow) do |result|
            next unless result.is_a?(Gaskit::FlowResult)

            flow = self.class.name || "Anonymous"
            status = result.status.to_s
            duration = result.duration.to_f

            labels = { flow: flow, status: status, **default_labels }

            Metrics.flow_duration.observe(duration, labels: labels)
            Metrics.flow_total.increment(labels: labels)

            next unless track_steps && Metrics.flow_step_duration && result.respond_to?(:steps)

            result.steps.each do |step|
              step_name = step[:operation]&.name || "Anonymous"
              step_result = step[:result] || {}
              step_status = (step_result[:status] || :unknown).to_s
              step_duration = step_result.dig(:meta, :duration).to_f

              step_labels = { flow: flow, step: step_name, status: step_status, **default_labels }
              Metrics.flow_step_duration.observe(step_duration, labels: step_labels)
            end
          end
        end
      end
    end
  end
end
