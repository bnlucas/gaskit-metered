# frozen_string_literal: true

RSpec.describe Gaskit::Metered::Hooks do
  let(:registry) { Prometheus::Client::Registry.new }

  before do
    Gaskit::Metered.configure do |c|
      c.registry = registry
    end
    Gaskit::Metered.install!
  end

  describe "operation hooks" do
    let(:success_op) do
      Class.new(Gaskit::Operation) do
        use_hooks :metered

        def self.name
          "SuccessOp"
        end

        def call
          "ok"
        end
      end
    end

    let(:failing_op) do
      Class.new(Gaskit::Operation) do
        use_hooks :metered

        error :not_found, "Resource not found", code: "E404"

        def self.name
          "FailingOp"
        end

        def call
          exit(:not_found)
        end
      end
    end

    let(:error_op) do
      Class.new(Gaskit::Operation) do
        use_hooks :metered

        def self.name
          "ErrorOp"
        end

        def call
          raise StandardError, "boom"
        end
      end
    end

    it "records duration on successful operation" do
      success_op.call

      metric = Gaskit::Metered::Metrics.operation_duration
      values = metric.values

      expect(values).not_to be_empty
    end

    it "increments total counter on successful operation" do
      success_op.call

      metric = Gaskit::Metered::Metrics.operation_total
      labels = { operation: "SuccessOp", status: "success" }
      expect(metric.get(labels: labels)).to eq(1.0)
    end

    it "does not increment error counter on success" do
      success_op.call

      metric = Gaskit::Metered::Metrics.operation_errors
      labels = { operation: "SuccessOp", status: "success", exit_key: "" }
      expect(metric.get(labels: labels)).to eq(0.0)
    end

    it "increments error counter with exit key on early exit" do
      failing_op.call

      metric = Gaskit::Metered::Metrics.operation_errors
      labels = { operation: "FailingOp", status: "early_exit", exit_key: "not_found" }
      expect(metric.get(labels: labels)).to eq(1.0)
    end

    it "increments total counter on early exit" do
      failing_op.call

      metric = Gaskit::Metered::Metrics.operation_total
      labels = { operation: "FailingOp", status: "early_exit" }
      expect(metric.get(labels: labels)).to eq(1.0)
    end

    it "increments error counter on exception" do
      error_op.call

      metric = Gaskit::Metered::Metrics.operation_errors
      labels = { operation: "ErrorOp", status: "failure", exit_key: "" }
      expect(metric.get(labels: labels)).to eq(1.0)
    end
  end

  describe "flow hooks" do
    let(:step_a) do
      Class.new(Gaskit::Operation) do
        def self.name
          "StepA"
        end

        def call(value)
          value + 1
        end
      end
    end

    let(:step_b) do
      Class.new(Gaskit::Operation) do
        def self.name
          "StepB"
        end

        def call(value)
          value * 2
        end
      end
    end

    let(:test_flow) do
      a = step_a
      b = step_b

      Class.new(Gaskit::Flow) do
        use_hooks :metered_flow

        step a
        step b

        define_method(:name) { "TestFlow" }

        class << self
          define_method(:name) { "TestFlow" }
        end
      end
    end

    it "records flow duration" do
      test_flow.call(1)

      metric = Gaskit::Metered::Metrics.flow_duration
      expect(metric.values).not_to be_empty
    end

    it "increments flow total counter" do
      test_flow.call(1)

      metric = Gaskit::Metered::Metrics.flow_total
      labels = { flow: "TestFlow", status: "success" }
      expect(metric.get(labels: labels)).to eq(1.0)
    end

    it "records per-step duration" do
      test_flow.call(1)

      metric = Gaskit::Metered::Metrics.flow_step_duration
      expect(metric.values).not_to be_empty
    end
  end
end
