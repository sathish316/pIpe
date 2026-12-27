# -*- encoding: utf-8 -*-
$:.push File.expand_path("../lib", __FILE__)
require "pipe/version"

Gem::Specification.new do |s|
  s.name        = "pipe"
  s.version     = Pipe::VERSION
  s.authors     = ["Sathish"]
  s.email       = ["sathish316@gmail.com"]
  s.homepage    = ""
  s.summary     = %q{pIpe is ifttt for websites/webservices linked to webservices/smartphones/laptops with sophisticated filters}
  s.description = %q{pIpe is ifttt for websites/webservices linked to webservices/smartphones/laptops with sophisticated filters. pIpe is like *nix pipe operator for linking websites, webservices, smartphones and laptops}

  s.rubyforge_project = "pipe"

  # Agent skills and instructions are for working on this repo, not part of the gem.
  s.files         = `git ls-files`.split("\n").reject { |f| f =~ %r{\A(\.agents/|\.claude/|\.gitmodules|AGENTS\.md|CLAUDE\.md)} }
  s.test_files    = `git ls-files -- {test,spec,features}/*`.split("\n")
  s.executables   = `git ls-files -- bin/*`.split("\n").map{ |f| File.basename(f) }
  s.require_paths = ["lib"]

  # specify any dependencies here; for example:
  s.add_runtime_dependency "active_support"
  s.add_runtime_dependency "xmpp4r"
  s.add_runtime_dependency "rb-appscript"
  # s.add_runtime_dependency "xmpp4r-simple"

  s.add_development_dependency "rake"
  s.add_development_dependency "rspec"
  s.add_development_dependency "fakeweb"
  s.add_development_dependency "mocha"
end
