# frozen_string_literal: true

RSpec.describe Gaskit::Metered::Configuration do
  subject(:config) { described_class.new }

  describe "defaults" do
    it "has no prefix" do
      expect(config.prefix).to be_nil
    end

    it "has empty default labels" do
      expect(config.default_labels).to eq({})
    end

    it "has default histogram buckets" do
      expect(config.buckets).to eq(Gaskit::Metered::Configuration::DEFAULT_BUCKETS)
    end

    it "uses the default Prometheus registry" do
      expect(config.registry).to eq(Prometheus::Client.registry)
    end

    it "tracks flow steps by default" do
      expect(config.track_flow_steps).to be true
    end
  end

  describe "#metric_name" do
    it "builds a name without prefix" do
      expect(config.metric_name("operation_total")).to eq(:gaskit_operation_total)
    end

    it "builds a name with prefix" do
      config.prefix = "myapp"
      expect(config.metric_name("operation_total")).to eq(:myapp_gaskit_operation_total)
    end

    it "ignores empty prefix" do
      config.prefix = ""
      expect(config.metric_name("operation_total")).to eq(:gaskit_operation_total)
    end
  end
end
