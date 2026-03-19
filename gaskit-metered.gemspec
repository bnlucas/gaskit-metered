# frozen_string_literal: true

require_relative "lib/gaskit/metered/version"

Gem::Specification.new do |spec|
  spec.name          = "gaskit-metered"
  spec.version       = Gaskit::Metered::VERSION
  spec.authors       = ["Nathan Lucas"]
  spec.email         = ["bnlucas@outlook.com"]

  spec.summary       = "Prometheus metrics for Gaskit operations and flows."
  spec.description   = "Gaskit::Metered provides automatic Prometheus instrumentation for Gaskit operations " \
                       "and flows via the hook system. Tracks operation duration, counts, errors, and early " \
                       "exits with configurable labels and histogram buckets."
  spec.homepage      = "https://github.com/bnlucas/gaskit-metered"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/bnlucas/gaskit-metered"
  spec.metadata["changelog_uri"]   = "https://github.com/bnlucas/gaskit-metered/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      f.start_with?(*%w[spec/ test/ features/ .git .github Gemfile Rakefile])
    end
  end

  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "gaskit", "~> 0.2"
  spec.add_dependency "prometheus-client", "~> 4.0"

  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "rubocop", "~> 1.60"
  spec.add_development_dependency "simplecov"
end
