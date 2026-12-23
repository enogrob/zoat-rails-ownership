# ZOAT Rails ownership case study

[Rails test workflow](https://github.com/enogrob/zoat-rails-ownership/actions/workflows/rails.yml)

A minimal Rails 8 API demonstrating a project-ownership decision. Ruby 3.3 and SQLite are used for a self-contained development and test setup.

## Run locally

Install Ruby 3.3 and Bundler, then run:

~~~sh
bundle install
RAILS_ENV=test bundle exec ruby bin/rails db:prepare
RAILS_ENV=test bundle exec ruby bin/rails test
~~~

For development, run `bundle exec ruby bin/rails db:prepare` and `bundle exec ruby bin/rails server`. Provision a user and issue a token in the Rails console with `user = User.create!(name: "Example"); token = user.issue_token!`. Send the token as `Authorization: Bearer <token>`. Create tasks through the console for this example.

## Decision trace

| ZOAT intention | Design and implementation | Verification |
|---|---|---|
| Only owners access project tasks | The index resolves the project through `current_user.projects`. | Owner can list; another user receives 404. |
| Only owners update task status | The update scopes tasks through the project's user ID. | Another user's update returns 404 and leaves the task unchanged. |
| Preserve valid task states | Model validation and a database check constrain status. | An invalid status is rejected. |
| Bound list responses | The query orders by creation time and ID and paginates at 50 records. | The pagination test checks both pages. |

The source intention is in `ownership.zoat`. Its design constraints are translated into the Rails code by the author. There is no ZOAT interpreter in this example.

The index on project ID, creation time and ID supports the list access pattern. No performance improvement is claimed without a measured query plan on representative data.

## Boundaries

This is a teaching application. It uses randomly generated bearer tokens stored as SHA-256 digests and returns the token once when issued. It does not implement registration, token expiry or rotation APIs, rate limiting, production deployment, or a full identity system. Use TLS and a production authentication design before deploying a real service.
