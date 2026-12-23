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

## Software Architect and specialist selection

The proposed coordinator is the Agency Agents Software Architect. The host can use
`SpecialistSelector` to select role definitions from explicit requirement flags.
Each selected role includes its source path and reason. Missing or non-boolean
flags stop selection so the host can ask for clarification.

~~~sh
ruby bin/select-specialists < examples/requirements.json
bundle exec ruby checks/specialist_selector_test.rb
~~~

`architecture-selection.zoat` expresses the proposed selection. The `select` block
is experimental notation. The Ruby selector implements a fixed policy over flags
provided by the caller. It does not interpret ZOAT or invoke AI agents. The host
would still need to read the selected role files and authorize any tool use.

The sample selects Backend Architect, Database Optimizer and Code Reviewer.
Set `requirements_unclear` to true to include Product Manager for discovery.

## Specification-driven development

The [ownership specification](specs/rails-ownership.md) records the intent,
acceptance criteria and rationale for the selector flags. The architect or
caller reviews it and supplies `examples/requirements.json`. This example
does not parse the specification automatically.

The Rails integration tests check the acceptance criteria. The selector tests
check the role-selection policy independently.

The [GitHub Spec Kit](https://github.github.com/spec-kit/) documentation describes
an agentic SDD process with specification, planning, implementation and
convergence. This example uses a small custom version of that loop.
