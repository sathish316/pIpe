#!/usr/bin/env ruby
# frozen_string_literal: true

# Sends a Pushover notification when a post about Apple is on the Hacker News
# front page. Run it from cron to get ifttt-style alerts:
#
#   PIPE_PUSHOVER_USER=user-key PIPE_PUSHOVER_API=app-token ruby examples/hacker_news_pushover_alert.rb

require_relative "../lib/pipe" # or `require "pipe"` once the gem is installed

hacker_news = Pipe::Input::HackerNews.new
apple_post = Pipe::Filter::JSONContains.new(attribute: "title", contains: "Apple")
pushover_message = Pipe::Output::Pushover.new(message: "Found an Apple post on Hacker News")
Pipe::Pipe.new(hacker_news, apple_post, pushover_message).execute
