# pIpe

pIpe is a small Ruby library, "ifttt for websites and webservices": an input
fetches items, a filter decides whether any item matters, and an output sends a
notification. `README.md` has the overview, and people run a pipe from a script
in cron (see `examples/`). It is published as the `pipe` gem (0.0.1 on
RubyGems is from 2012; the current version is in `lib/pipe/version.rb`), and
work is tracked partly on the Trello board "Pipe".

## Commands

```sh
bundle install
bundle exec rake                 # specs + standardrb; run before calling a change done
bundle exec rspec                # specs only
bundle exec standardrb --fix     # format and lint
PIPE_PUSHOVER_USER=... PIPE_PUSHOVER_API=... ruby examples/hacker_news_pushover_alert.rb
```

Ruby 4.0 (`.ruby-version`); the gemspec supports Ruby 3.3 and later, and CI
(`.github/workflows/ci.yml`) runs Ruby 3.3, 3.4 and 4.0.

## Layout

- `lib/pipe.rb`: requires everything and defines `Pipe::Pipe.new(input, filter, output).execute`.
- `lib/pipe/source/`: generic sources. A source has `#get` returning an array of items (hashes with string keys).
- `lib/pipe/input/`: ready-made sources for one site, subclassing a source (e.g. `HackerNews < Source::JSONFeed`).
- `lib/pipe/filter/`: a filter has `#match?(item)` returning true or false.
- `lib/pipe/sink/`: generic sinks. A sink has `#post` and raises `Pipe::HTTPError` when the service refuses.
- `lib/pipe/output/`: ready-made sinks configured from `PIPE_*` environment variables, with options overriding the environment.
- Empty classes in `source/` and `sink/` are planned features, not bugs; the README lists them for contributors.
- `spec/` mirrors `lib/pipe/`, one spec file per class.

## Conventions

- Runtime code uses only the Ruby standard library (`json`, `net/http`, `uri`). Adding a runtime gem needs a reason in the PR.
- Specs never reach the network: WebMock blocks it, so stub every request with `stub_request`. Mocks use mocha (`expects`, `stubs`).
- Use RSpec `expect` syntax; monkey patching is disabled.
- Every file starts with `# frozen_string_literal: true` and passes standardrb.
- A new source or sink gets specs, a README row under "What works today", and an example in `examples/` if it is user-facing.
- Secrets only come from environment variables named `PIPE_<SERVICE>_<KEY>`; never commit them.
- One PR per piece of work against `develop`. The maintainer tests and merges; don't merge.

## Agent skills

Skills live in `.agents/skills`, and `.claude/skills` is a symlink to it.
`.agents/skills.yaml` lists them: the pstack skills (start with `poteto-mode`,
which picks the right workflow for a task), the `pdlc-*` product development
skills, and `ponytail-review` for reviewing a change before a PR.

The skills come from git repos pinned as submodules in `.agents/skills-repos`,
which `git clone --recurse-submodules` leaves out. After cloning, and after
editing `.agents/skills.yaml`, run `.agents/install-skills.sh`. Don't edit files
under `.agents/skills-repos`: change a source's `ref` in `.agents/skills.yaml`
instead. A skill made for this repo alone goes in `.agents/skills/<name>/SKILL.md`
as a normal folder. Skills that need per-repo settings (the `pdlc-*` skills) keep
them under `config:` in `.agents/skills.yaml`, which is committed.
