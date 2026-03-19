# Gaskit::Metered

Prometheus instrumentation for [Gaskit](https://github.com/bnlucas/gaskit) operations and flows. Automatically tracks duration, counts, errors, and early exits via Gaskit's hook system — zero changes to your existing operations.

## Installation

Add to your Gemfile:

```ruby
gem "gaskit-metered"
```

Then run:

```bash
$ bundle install
```

## Setup

Configure and install during application boot:

```ruby
require "gaskit/metered"

Gaskit::Metered.configure do |config|
  config.prefix = "myapp"                                    # metric name prefix (optional)
  config.default_labels = { env: "production" }              # labels added to every metric (optional)
  config.buckets = [0.005, 0.01, 0.05, 0.1, 0.5, 1, 5, 10] # histogram buckets (optional)
  config.registry = Prometheus::Client.registry              # Prometheus registry (optional)
  config.track_flow_steps = true                             # per-step flow metrics (default: true)
end

Gaskit::Metered.install!
```

All configuration options are optional. Calling `install!` with no configuration uses sensible defaults.

## Usage

### Operations

Enable metrics on an operation with `use_hooks :metered`:

```ruby
class CreateUser < Gaskit::Operation
  use_hooks :metered

  error :invalid_email, "Email is invalid", code: "USR-001"

  def call(email:, name:)
    exit(:invalid_email) unless valid_email?(email)
    User.create!(email: email, name: name)
  end
end
```

Every call to `CreateUser.call` now emits:

- `myapp_gaskit_operation_duration_seconds` — histogram of execution time
- `myapp_gaskit_operation_total` — counter of executions
- `myapp_gaskit_operation_errors_total` — counter of failures and early exits (with `exit_key` label)

### Flows

Enable metrics on a flow with `use_hooks :metered_flow`:

```ruby
class OnboardingFlow < Gaskit::Flow
  use_hooks :metered_flow

  step CreateUser
  step SendWelcomeEmail
  step ProvisionAccount
end
```

Every call to `OnboardingFlow.call` emits:

- `myapp_gaskit_flow_duration_seconds` — histogram of total flow time
- `myapp_gaskit_flow_total` — counter of flow executions
- `myapp_gaskit_flow_step_duration_seconds` — histogram per step (with `step` label)

### Enabling All Hooks

If you want every operation/flow to emit metrics without tagging each class, use `use_hooks` with no arguments to enable all registered hooks:

```ruby
class MyOperation < Gaskit::Operation
  use_hooks  # enables :metered, :metered_flow, and any other registered hooks
end
```

## Metrics Reference

All metric names are prefixed with `gaskit_` (or `{prefix}_gaskit_` if a prefix is configured).

| Metric | Type | Labels | Description |
|---|---|---|---|
| `gaskit_operation_duration_seconds` | Histogram | `operation`, `status` | Operation execution duration |
| `gaskit_operation_total` | Counter | `operation`, `status` | Total operations executed |
| `gaskit_operation_errors_total` | Counter | `operation`, `status`, `exit_key` | Operation errors and early exits |
| `gaskit_flow_duration_seconds` | Histogram | `flow`, `status` | Flow execution duration |
| `gaskit_flow_total` | Counter | `flow`, `status` | Total flows executed |
| `gaskit_flow_step_duration_seconds` | Histogram | `flow`, `step`, `status` | Per-step duration within flows |

### Labels

- **`operation`** / **`flow`** — the class name (e.g. `"CreateUser"`, `"OnboardingFlow"`)
- **`status`** — one of `"success"`, `"failure"`, or `"early_exit"`
- **`exit_key`** — the symbolic exit key (e.g. `"invalid_email"`) for early exits, empty string otherwise
- **`step`** — the operation class name for a flow step (e.g. `"SendWelcomeEmail"`)

Any `default_labels` configured are appended to every metric.

## Rack Middleware

Expose a `/metrics` endpoint for Prometheus scraping:

```ruby
require "gaskit/metered/middleware"

# config.ru or Rails middleware
use Gaskit::Metered::Middleware
```

Options:

```ruby
use Gaskit::Metered::Middleware,
  path: "/-/metrics",          # custom path (default: "/metrics")
  registry: custom_registry    # override registry (default: configured registry)
```

## Configuration Reference

| Option | Type | Default | Description |
|---|---|---|---|
| `prefix` | `String` | `nil` | Prepended to all metric names (e.g. `"myapp"` → `myapp_gaskit_*`) |
| `default_labels` | `Hash` | `{}` | Labels added to every metric |
| `buckets` | `Array<Float>` | `[0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10]` | Histogram bucket boundaries in seconds |
| `registry` | `Prometheus::Client::Registry` | `Prometheus::Client.registry` | Prometheus registry for metric registration |
| `track_flow_steps` | `Boolean` | `true` | Whether to emit per-step duration metrics for flows |

## Requirements

- Ruby >= 2.7.0
- [gaskit](https://github.com/bnlucas/gaskit) ~> 0.2
- [prometheus-client](https://github.com/prometheus/client_ruby) ~> 4.0

## Development

```bash
$ bundle install
$ bundle exec rspec
```

## License

The gem is available as open source under the terms of the [MIT License](LICENSE.txt).
