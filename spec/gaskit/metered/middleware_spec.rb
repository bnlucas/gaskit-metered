# frozen_string_literal: true

RSpec.describe Gaskit::Metered::Middleware do
  let(:registry) { Prometheus::Client::Registry.new }
  let(:app) { ->(env) { [200, {}, ["OK"]] } }
  let(:middleware) { described_class.new(app, registry: registry) }

  before do
    Gaskit::Metered.configure do |c|
      c.registry = registry
    end
  end

  describe "#call" do
    it "serves metrics on /metrics" do
      env = { "PATH_INFO" => "/metrics", "REQUEST_METHOD" => "GET" }
      status, headers, body = middleware.call(env)

      expect(status).to eq(200)
      expect(headers["content-type"]).to include("text/plain")
    end

    it "passes through non-metrics requests" do
      env = { "PATH_INFO" => "/", "REQUEST_METHOD" => "GET" }
      status, _, body = middleware.call(env)

      expect(status).to eq(200)
      expect(body).to eq(["OK"])
    end

    it "passes through POST to /metrics" do
      env = { "PATH_INFO" => "/metrics", "REQUEST_METHOD" => "POST" }
      status, _, body = middleware.call(env)

      expect(status).to eq(200)
      expect(body).to eq(["OK"])
    end

    context "with custom path" do
      let(:middleware) { described_class.new(app, path: "/-/metrics", registry: registry) }

      it "serves metrics on the custom path" do
        env = { "PATH_INFO" => "/-/metrics", "REQUEST_METHOD" => "GET" }
        status, _, _ = middleware.call(env)

        expect(status).to eq(200)
      end

      it "does not serve on the default path" do
        env = { "PATH_INFO" => "/metrics", "REQUEST_METHOD" => "GET" }
        _, _, body = middleware.call(env)

        expect(body).to eq(["OK"])
      end
    end
  end
end
