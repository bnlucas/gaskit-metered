# frozen_string_literal: true

RSpec.describe Gaskit::Metered do
  describe ".configure" do
    it "yields the configuration" do
      described_class.configure do |config|
        config.prefix = "test"
      end

      expect(described_class.configuration.prefix).to eq("test")
    end
  end

  describe ".install!" do
    let(:registry) { Prometheus::Client::Registry.new }

    before do
      described_class.configure do |c|
        c.registry = registry
      end
    end

    it "registers metrics" do
      described_class.install!

      expect(Gaskit::Metered::Metrics.operation_duration).not_to be_nil
      expect(Gaskit::Metered::Metrics.operation_total).not_to be_nil
    end

    it "registers hooks" do
      described_class.install!

      expect(Gaskit.hooks.registered?(:after, :metered)).to be true
      expect(Gaskit.hooks.registered?(:after, :metered_flow)).to be true
    end
  end

  describe ".reset!" do
    it "resets configuration to defaults" do
      described_class.configure { |c| c.prefix = "test" }
      described_class.reset!

      expect(described_class.configuration.prefix).to be_nil
    end
  end
end
