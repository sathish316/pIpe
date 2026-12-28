## pIpe

ifttt is awesome for popular channels like Twitter, Facebook, Email etc. But if you want to customize channels to use any json or xml feed it isn't of much help.

pIpe is ifttt like library for websites/webservices linked to webservices/smartphones/desktops with advanced filters.

It is the ultimate in web automation. It will even work for website content.

```ruby
require "pipe"

hacker_news = Pipe::Input::HackerNews.new
apple_post = Pipe::Filter::JSONContains.new(attribute: "title", contains: "Apple")
pushover = Pipe::Output::Pushover.new(message: "Found an Apple post on Hacker News")
Pipe::Pipe.new(hacker_news, apple_post, pushover).execute
```

To run this alert like ifttt, add [the example script](examples/hacker_news_pushover_alert.rb) to crontab:

```
*/15 * * * * cd /path/to/pIpe && PIPE_PUSHOVER_USER=... PIPE_PUSHOVER_API=... ruby examples/hacker_news_pushover_alert.rb
```

### Install

pIpe needs Ruby 3.3 or later, and is developed on Ruby 4.0 (see `.ruby-version`).
It uses only the Ruby standard library at runtime.

Add to your Gemfile:

```ruby
gem "pipe", github: "sathish316/pIpe"
```

### Agent skills

The repo comes with PDLC, pstack and ponytail-review skills for coding agents. [.agents/skills.yaml](.agents/skills.yaml) lists them, and this installs them after a clone:

```
.agents/install-skills.sh
```

### What works today

| Kind | Class | Notes |
| --- | --- | --- |
| Source | `Pipe::Source::JSONFeed` | Any JSON URL |
| Input | `Pipe::Input::HackerNews` | Front page from the [official Hacker News API](https://github.com/HackerNews/API); `limit:` sets how many stories (default 30) |
| Filter | `Pipe::Filter::JSONContains` | `attribute:` matches the regular expression `contains:` |
| Sink | `Pipe::Sink::Pushover` | [Pushover](https://pushover.net) push notifications |
| Output | `Pipe::Output::Pushover` | Pushover with keys from the environment |

The Gtalk and Growl outputs were removed in 0.1.0 because both services have shut down.

### Settings

For Pushover, set:

```
PIPE_PUSHOVER_USER   # your user key
PIPE_PUSHOVER_API    # your application token
```

### Develop

```
bundle install
bundle exec rake        # runs the specs and standardrb
bundle exec rspec       # specs only
bundle exec standardrb --fix
```

Specs use WebMock, so they never call real APIs. CI runs them on Ruby 3.3, 3.4 and 4.0.

Coding agents read [AGENTS.md](AGENTS.md) (`CLAUDE.md` links to it) for the commands, layout and conventions.

### Contribute

pIpe is still a work in progress. To contribute, fork and fill in one of the
unfinished sources and sinks in `lib/pipe`. A source has `#get` returning an
array of items, a filter has `#match?(item)`, and a sink has `#post`.

Planned sources:

1. Any json feed
2. Any xml/rss feed
3. Any website with changes detected from html
4. Twitter

Planned sinks:

1. Any webservice
2. Desktop notifications
3. iPhone / Android
4. Email, Instant Message, Text Message
5. Twitter, Google Calendar, Todo lists etc

pIpe has advanced filters and will not be limited to one input and output.
