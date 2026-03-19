# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-03-19

### Added

- `Gaskit::Metered.configure` and `Gaskit::Metered.install!` for setup.
- `Configuration` with support for metric prefix, default labels, histogram buckets, and custom Prometheus registry.
- `Metrics` module registering operation and flow Prometheus metrics (histograms and counters).
- `:metered` after hook for operations tracking duration, total count, and errors/early exits.
- `:metered_flow` after hook for flows tracking duration, total count, and per-step duration.
- `Gaskit::Metered::Middleware` Rack middleware for exposing a `/metrics` endpoint with configurable path.
- `track_flow_steps` configuration option to disable per-step flow metrics.
