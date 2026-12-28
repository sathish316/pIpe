# frozen_string_literal: true

require_relative "lib/pipe/version"

Gem::Specification.new do |s|
  s.name = "pipe"
  s.version = Pipe::VERSION
  s.authors = ["Sathish"]
  s.email = ["sathish316@gmail.com"]
  s.homepage = "https://github.com/sathish316/pIpe"
  s.summary = "pIpe is ifttt for websites/webservices linked to webservices/smartphones/laptops with sophisticated filters"
  s.description = "pIpe is ifttt for websites/webservices linked to webservices/smartphones/laptops with sophisticated filters. " \
    "pIpe is like *nix pipe operator for linking websites, webservices, smartphones and laptops"

  s.required_ruby_version = ">= 3.3"
  s.metadata = {
    "source_code_uri" => "https://github.com/sathish316/pIpe",
    "rubygems_mfa_required" => "true"
  }

  # Only the library: agent skills and instructions are for working on this repo.
  s.files = Dir["lib/**/*.rb", "README.md"]
  s.require_paths = ["lib"]
end
