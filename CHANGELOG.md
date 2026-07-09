# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

- Define audit wrappers in a module prepended to the test case class so that
  libraries which later re-define `visit` and the `click_*` methods directly on
  `ActionDispatch::SystemTestCase` (like [turbo-rails][]) no longer overwrite
  the wrappers and silently disable auditing

  *Raghu Betina*

- Add support for `:cuprite` and `:playwright` system test drivers
- Drop support for [End of Life Ruby versions 3.0 and 3.1](https://www.ruby-lang.org/en/downloads/branches/)
- Drop support for [End of Life Rails versions 6.1, 7.0, and 7.1](https://rubyonrails.org/maintenance)

[turbo-rails]: https://github.com/hotwired/turbo-rails/blob/main/lib/turbo/system_test_helper.rb

## 0.2.0 (April 08, 2024)

- Remove unused `require "axe-capybara"` statement

  *Sean Doyle*

- Drop support for [End of Life Ruby version 2.7](https://www.ruby-lang.org/en/downloads/branches/)

  *Sean Doyle*

## 0.1.1 (September 26, 2023)

- Support Capybara's modal block helpers like [accept_alert][]

  *Sean Doyle*

[accept_alert]: https://rubydoc.info/github/teamcapybara/capybara/master/Capybara/Session:accept_alert

## 0.1.0

- Initial release
