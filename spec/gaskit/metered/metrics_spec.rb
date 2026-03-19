# frozen_string_literal: true

RSpec.describe Gaskit::Metered::Metrics do
  after { described_class.reset! }

  describe ".register!" do
    let(:registry) { Prometheus::Client::Registry.new }
    let(:config) do
      Gaskit::Metered::Configuration.new.tap do |c|
        c.registry = registry
      end
    end

    before { described_class.register!(config) }

    it "registers operation duration histogram" do
      expect(described_class.operation_duration).to be_a(Prometheus::Client::Histogram)
    end

    it "registers operation total counter" do
      expect(described_class.operation_total).to be_a(Prometheus::Client::Counter)
    end

    it "registers operation errors counter" do
      expect(described_class.operation_errors).to be_a(Prometheus::Client::Counter)
    end

    it "registers flow duration histogram" do
      expect(described_class.flow_duration).to be_a(Prometheus::Client::Histogram)
    end

    it "registers flow total counter" do
      expect(described_class.flow_total).to be_a(Prometheus::Client::Counter)
    end

    it "registers flow step duration histogram" do
      expect(described_class.flow_step_duration).to be_a(Prometheus::Client::Histogram)
    end
  end

  describe ".register! with track_flow_steps disabled" do
    let(:registry) { Prometheus::Client::Registry.new }
    let(:config) do
      Gaskit::Metered::Configuration.new.tap do |c|
        c.registry = registry
        c.track_flow_steps = false
      end
    end

    before { described_class.register!(config) }

    it "does not register flow step duration histogram" do
      expect(described_class.flow_step_duration).to be_nil
    end
  end

  describe ".reset!" do
    it "clears all metric references" do
      registry = Prometheus::Client::Registry.new
      config = Gaskit::Metered::Configuration.new.tap { |c| c.registry = registry }

      described_class.register!(config)
      described_class.reset!

      expect(described_class.operation_duration).to be_nil
      expect(described_class.operation_total).to be_nil
      expect(described_class.operation_errors).to be_nil
      expect(described_class.flow_duration).to be_nil
      expect(described_class.flow_total).to be_nil
      expect(described_class.flow_step_duration).to be_nil
    end
  end
end
