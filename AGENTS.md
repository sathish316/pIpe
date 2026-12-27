# pIpe

pIpe is a small Ruby library, "ifttt for websites and webservices": an input
fetches items, a filter decides whether any item matters, and an output sends a
notification. `README.md` has the overview, and people run a pipe from a script
in cron (see `examples/`).

## Layout

- `lib/pipe.rb`: requires everything and defines `Pipe::Pipe.new(input, filter, output).execute`
- `lib/pipe/source/`: generic sources; `#get` returns an array of items
- `lib/pipe/input/`: ready-made sources for one site, subclassing a source
- `lib/pipe/filter/`: `#match?(item)` says whether an item matters
- `lib/pipe/sink/`: generic sinks; `#post` sends the notification
- `lib/pipe/output/`: ready-made sinks that read their settings from `PIPE_*` environment variables
- `spec/`: RSpec specs, laid out like `lib/pipe/`

Empty classes in `source/` and `sink/` are planned features, not bugs.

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
