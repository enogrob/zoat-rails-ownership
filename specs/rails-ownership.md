# Rails ownership specification

## Intent

Design a Rails API for projects and tasks. Authenticated users may access only
their own projects and tasks.

## Acceptance criteria

- A user creates a project owned by that user, even if another user ID is sent.
- An owner can list their project's tasks with pagination.
- A different user receives 404 when listing or updating those tasks.
- A denied update leaves the task unchanged.
- Invalid task statuses are rejected.

## Selection inputs

The Software Architect reviews the specification and records the following
explicit flags in `examples/requirements.json`.

| Flag | Value in this example | Reason |
|---|---|---|
| api_design | true | The endpoints and ownership rules need a contract. |
| database_design | true | Projects and tasks need relations and constraints. |
| code_review | true | Access checks and status changes need review. |
| requirements_unclear | false | The example states its scope and acceptance criteria. |

If requirements remain unclear, set the last flag to true and involve the
Product Manager in discovery. The selector does not infer these values from
this document.

## Verification

The Rails integration tests in `test/integration/ownership_test.rb` exercise
the acceptance criteria. The selector tests in `checks/specialist_selector_test.rb`
check the role-selection policy. The host must review new evidence when the
specification changes.

## Plan and convergence

1. Clarify any unresolved acceptance criteria with the Product Manager.
2. Have the Software Architect select specialists from the reviewed flags.
3. Translate the contract into Rails routes, scoped queries and constraints.
4. Run the integration and selector tests. Review failures and revise the
   specification or implementation as appropriate.

Convergence here means the recorded acceptance checks pass for the reviewed
revision. It does not establish that every possible requirement has been met.
The process is inspired by [GitHub Spec Kit](https://github.github.com/spec-kit/).
This example does not install or execute Spec Kit.
