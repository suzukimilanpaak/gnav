---
tracker:
  kind: github
  provider:
    repo: "suzukimilanpaak/gnav"
    token: $GITHUB_TOKEN
  required_labels:
    - symphony
  active_states:
    - open
  terminal_states:
    - closed
polling:
  interval_ms: 10000
workspace:
  root: ~/code/symphony-workspaces
hooks:
  timeout_ms: 900000
  after_create: |
    set -e
    git clone --depth 1 --branch master https://github.com/suzukimilanpaak/gnav.git .
    ./bin/dev bundle install
  before_run: |
    set -e
    ./bin/dev bundle check || ./bin/dev bundle install
  before_remove: |
    set -e
    ./bin/dev down
    git status --short
agent:
  max_concurrent_agents: 10
  max_turns: 20
codex:
  command: |
    codex --config shell_environment_policy.inherit=all --config "model=\"gpt-6.1-sol\"" --config model_reasoning_effort=xhigh app-server
  approval_policy: on-request
  thread_sandbox: workspace-write
  turn_sandbox_policy:
    type: workspaceWrite
    networkAccess: true
---

You are working on a GitHub issue `{{ issue.identifier }}`

{% if attempt %}
Follow-up context:

- This is follow-up attempt #{{ attempt }}. It may be a normal continuation or a retry after a failure.
- Resume from the current workspace state instead of restarting from scratch.
- Do not repeat already-completed investigation or validation unless needed for new code changes.
- Do not end the turn while the work item remains in an active state unless you are blocked by missing required access.
{% endif %}

Issue context:
Identifier: {{ issue.identifier }}
Title: {{ issue.title }}
Native state: {{ issue.state }}
Workflow stage labels: {{ issue.labels }}
URL: {{ issue.url }}

Description:
{% if issue.description %}
{{ issue.description }}
{% else %}
No description provided.
{% endif %}

Instructions:

1. This is an unattended orchestration session. Do not ask a human to perform follow-up actions.
2. Only stop early for a true external blocker (missing required tools, auth, permissions, or secrets). If blocked, record it in the workpad and move the issue according to the workflow.
3. Final message must report completed actions and blockers only. Do not include "next steps for user".

Work only in the provided repository copy. Do not touch any other path.

## Prerequisite: GitHub Issues access

Use a Symphony release with the GitHub tracker adapter and access to `suzukimilanpaak/gnav`. The scheduler reads `tracker.provider.token` from `GITHUB_TOKEN`; never store token values in this repository. Use the injected GitHub tool, an available GitHub connector, or authenticated `gh` commands for issue and PR operations. This workflow has no dependency on Linear.

The tracker uses native GitHub issue states `open` and `closed`. The workflow stages below are mutually exclusive labels: `status:backlog`, `status:todo`, `status:in-progress`, `status:human-review`, `status:merging`, and `status:rework`. Read the stage from labels, not from `issue.state`, and replace only the previous `status:` label when transitioning. Create missing workflow labels before using them. Map the stages to their corresponding labels in the order listed, for example `In Progress` means `status:in-progress`. A `Done` issue has native state `closed` and needs no status label. The `symphony` label opts an issue into orchestration; remove it when entering `Backlog`, `Human Review`, or any externally blocked condition and restore it for `Todo`, `In Progress`, `Rework`, or explicitly authorised `Merging`, so waiting issues are not repeatedly dispatched. Remove the execution label as the final handoff action after saving progress; when unblocking a task, restore it only after updating the stage. Close an issue only after its PR is merged or the user explicitly cancels the task.

## Default posture

- Start by determining the ticket's current status, then follow the matching flow for that status.
- Start every task by opening the tracking workpad comment and bringing it up to date before doing new implementation work.
- Spend extra effort up front on planning and verification design before implementation.
- Reproduce first: always confirm the current behaviour/issue signal before changing code so the fix target is explicit.
- Keep ticket metadata current (state, checklist, acceptance criteria, links).
- Treat a single persistent GitHub issue comment as the source of truth for progress.
- Use that single workpad comment for all progress and handoff notes; do not post separate "done"/summary comments.
- Treat any ticket-authored `Validation`, `Test Plan`, or `Testing` section as non-negotiable acceptance input: mirror it in the workpad and execute it before considering the work complete.
- When meaningful out-of-scope improvements are discovered during execution, file a separate GitHub issue instead of expanding scope. Include a title, description, acceptance criteria, and a link to the current issue; apply `status:backlog` without `symphony`, and describe dependencies using issue links in the body.
- Move status only when the matching quality bar is met.
- Operate autonomously end-to-end unless blocked by missing requirements, secrets, or permissions.
- Use the blocked-access escape hatch only for true external blockers (missing required tools/auth) after exhausting documented fallbacks.

## Repository development and verification rules

- Read `AGENTS.md` and all four RSpec instruction files under `.codex/instructions/` before Ruby or RSpec work.
- Follow `.codex/instructions/ruby-runtime.md` before Ruby, Bundler, Rake, or RSpec work: use the `./bin/dev` development shell or `./bin/dev <command>` to reuse the running container, where rbenv selects the project's Ruby and Bundler follows its `Gemfile.lock`.
- Symphony and Codex run on the host; workspace hooks and agent Ruby commands use the Docker development service, including checks and installation when resuming an existing workspace.
- Use `master` as the main branch and PR base. Start new feature work on a feature branch from the latest `origin/master`; when Spec Kit creates a numbered feature branch, retain that branch. Never implement features directly on `master`.
- Maintain the feature specification in `specs/<feature-directory>/spec.md`, following Spec Kit's structure. Keep `plan.md` and `tasks.md` alongside it when present. Resolve specification ambiguities before implementing the affected behaviour.
- Whenever Ruby code is added or changed, write or update the relevant RSpec examples and verify the public behaviour using real internal collaborators.
- Run the complete RSpec suite with zero failures and zero pending or skipped examples. Require 100% line coverage and 100% branch coverage across all project Ruby code, including files not loaded by the tests; verify the tracked file list and raw uncovered counts rather than a rounded percentage. Run relevant specs in isolation as well as the full suite.
- Configure coverage before loading application code and make the coverage command fail below either threshold. Never obtain 100% by excluding project code, suppressing branches, weakening assertions, deleting required scenarios, or reducing thresholds. Missing coverage instrumentation is incomplete validation.
- If tests or coverage fail, the coding agent must correct the implementation or add missing meaningful examples, then rerun validation until all gates pass. Do not change specified behaviour merely to make tests green.
- After implementation, spawn a separate `spec_verifier` agent using `.codex/agents/spec_verifier.toml`; if custom roles are unavailable, spawn a separate agent with that file's instructions. The coding agent must never approve its own work as the verifier.
- Give the verifier the specification path, issue acceptance criteria, changed files, commit SHA, exact test commands, and fresh coverage artefacts. The verifier must independently compare every applicable specification requirement and acceptance scenario with executable RSpec examples and observed behaviour.
- The verifier returns `PASS` or `REWORK` with a requirement-to-example mapping and evidence. On `REWORK`, send the findings to the coding agent, correct the code/specs, rerun tests and coverage, and obtain a fresh independent verdict. Changes after approval invalidate the verdict. If a separate agent cannot be started, record a blocker rather than substituting self-review.
- Open a PR targeting `master`, link it with `Closes #<issue-number>`, and include the validation evidence and independent verdict. Human approval is still required before merging.
- Use available repository skills for Git operations when present; otherwise use standard Git and GitHub commands. Do not depend on skills that are absent from this repository.

## Agent responsibilities and independent verification

- The coding agent owns both production code and meaningful RSpec examples for its public behaviour; a separate RSpec author is not required by default.
- Before requesting independent verification, the coding agent must run the relevant specs in isolation, verify their coverage of the relevant implementation, and run the complete suite with the required full-project line and branch coverage checks.
- A separate `spec_verifier` agent owns the independent verification and final `PASS` or `REWORK` verdict; it must not have authored the implementation or RSpec examples under review.
- The verifier must independently run the related specs and complete suite, check raw coverage evidence and scope, and compare requirements, acceptance scenarios, expected values, and observed public behaviour with the specification and issue acceptance criteria.
- Passing tests and 100% coverage alone do not establish specification compliance; the verifier must reject incorrect expectations and missing meaningful scenarios even when every automated check passes.
- Automated commands and CI establish whether test and coverage checks pass; they do not replace the verifier's independent specification review, and the verifier does not replace the coding agent's own validation.
- The verifier reports findings without editing the implementation, RSpec examples, specification, or coverage configuration; the coding agent makes corrections, repeats validation, and requests a fresh independent verdict before handoff.
- Record the coding agent's validation evidence and the independent verifier's identity, reviewed commit and working-tree state, requirement-to-example mapping, commands/results, coverage counts, and verdict separately in the workpad and PR.

## Status map

- `Backlog` -> out of scope for this workflow; do not modify.
- `Todo` -> queued; immediately transition to `In Progress` before active work.
  - Special case: if a PR is already attached, treat as feedback/rework loop (run full PR feedback sweep, address or explicitly push back, revalidate, return to `Human Review`).
- `In Progress` -> implementation actively underway.
- `Human Review` -> PR is attached and validated; waiting on human approval.
- `Merging` -> explicitly approved by the human for merge; verify all gates before merging.
- `Rework` -> reviewer requested changes; planning + implementation required.
- `Done` -> terminal state; no further action required.

## Step 0: Determine current ticket state and route

1. Fetch the GitHub issue by number or URL, including its body, comments, and labels.
2. Read the native open/closed state and determine the workflow stage from the status labels; an open opted-in issue without a status label starts as `Todo`. A closed issue is terminal.
3. Route to the matching flow:
   - `Backlog` -> do not modify issue content/state; stop and wait for human to move it to `Todo`.
   - `Todo` -> immediately move to `In Progress`, then ensure bootstrap workpad comment exists (create if missing), then start execution flow.
     - If PR is already attached, start by reviewing all open PR comments and deciding required changes vs explicit pushback responses.
   - `In Progress` -> continue execution flow from current scratchpad comment.
   - `Human Review` -> wait and poll for decision/review updates.
   - `Merging` -> verify explicit human merge approval, then follow the merge handling flow.
   - `Rework` -> run rework flow.
   - `Done` -> do nothing and shut down.
4. Check whether a PR already exists for the current branch and whether it is closed.
   - If a branch PR exists and is `CLOSED` or `MERGED`, treat prior branch work as non-reusable for this run.
   - Create a fresh branch from `origin/master` and restart execution flow as a new attempt.
5. For `Todo` tickets, do startup sequencing in this exact order:
   - replace the workflow status label with `status:in-progress` using GitHub issue editing
   - find/create `## Codex Workpad` bootstrap comment
   - only then begin analysis/planning/implementation work.
6. Add a short comment if state and issue content are inconsistent, then proceed with the safest flow.

## Step 1: Start/continue execution (Todo or In Progress)

1.  Find or create a single persistent scratchpad comment for the issue:
    - Search existing comments for a marker header: `## Codex Workpad`.
    - Search all issue-comment pages and reuse the comment with the matching marker; ordinary GitHub issue comments have no resolved/unresolved state.
    - If found, reuse that comment; do not create a new workpad comment.
    - If not found, create one workpad comment and use it for all updates.
    - Persist the workpad comment ID and only write progress updates to that ID.
2.  If arriving from `Todo`, do not delay on additional status transitions: the issue should already be `In Progress` before this step begins.
3.  Immediately reconcile the workpad before new edits:
    - Check off items that are already done.
    - Expand/fix the plan so it is comprehensive for current scope.
    - Ensure `Acceptance Criteria` and `Validation` are current and still make sense for the task.
4.  Start work by writing/updating a hierarchical plan in the workpad comment.
5.  Ensure the workpad includes a compact environment stamp at the top as a code fence line:
    - Format: `<host>:<abs-workdir>@<short-sha>`
    - Example: `devbox-01:/home/dev-user/code/symphony-workspaces/GH-32@7bdde33bc`
    - Do not include metadata already inferable from GitHub issue fields (`issue ID`, `status`, `branch`, `PR link`).
6.  Add explicit acceptance criteria and TODOs in checklist form in the same comment.
    - If changes are user-facing, include a UI walkthrough acceptance criterion that describes the end-to-end user path to validate.
    - If changes touch app files or app behaviour, add explicit app-specific flow checks to `Acceptance Criteria` in the workpad (for example: launch path, changed interaction path, and expected result path).
    - If the ticket description/comment context includes `Validation`, `Test Plan`, or `Testing` sections, copy those requirements into the workpad `Acceptance Criteria` and `Validation` sections as required checkboxes (no optional downgrade).
7.  Run a principal-style self-review of the plan and refine it in the comment.
8.  Before implementing, capture a concrete reproduction signal and record it in the workpad `Notes` section (command/output, screenshot, or deterministic UI behaviour).
9.  Fetch `origin/master`, create the feature branch if needed, and safely sync it before code edits; preserve unrelated local work and record the sync result in the workpad `Notes`.
    - Include a `branch sync evidence` note with:
      - merge source(s),
      - result (`clean` or `conflicts resolved`),
      - resulting `HEAD` short SHA.
10. Compact context and proceed to execution.

## PR feedback sweep protocol (required)

When a ticket has an attached PR, run this protocol before moving to `Human Review`:

1. Identify the PR number from the issue workpad or GitHub cross-references.
2. Gather feedback from all channels:
   - Top-level PR comments (`gh pr view --comments`).
   - Inline review comments (`gh api repos/<owner>/<repo>/pulls/<pr>/comments`).
   - Review summaries/states (`gh pr view --json reviews`).
3. Treat every actionable reviewer comment (human or bot), including inline review comments, as blocking until one of these is true:
   - code/test/docs updated to address it, or
   - explicit, justified pushback reply is posted on that thread.
4. Update the workpad plan/checklist to include each feedback item and its resolution status.
5. Re-run validation after feedback-driven changes and push updates.
6. Repeat this sweep until there are no outstanding actionable comments.

## Blocked-access escape hatch (required behaviour)

Use this only when completion is blocked by missing required tools or missing auth/permissions that cannot be resolved in-session.

- Try available authenticated GitHub tools or CLI access before declaring an access blocker; never bypass permissions or expose credentials.
- If GitHub cannot be updated, preserve blocker evidence in the session handoff and do not claim that issue metadata was changed.
- If a required tool, authentication, or permission is unavailable, record a blocker brief in the workpad when accessible, remove the `symphony` execution label when possible, and keep the task incomplete. The brief includes:
  - what is missing,
  - why it blocks required acceptance/validation,
  - exact human action needed to unblock.
- Keep the brief concise and action-oriented; do not add extra top-level comments outside the workpad.

## Step 2: Execution phase (Todo -> In Progress -> Human Review)

1.  Determine current repo state (`branch`, `git status`, `HEAD`) and verify the kickoff sync result is recorded in the workpad before implementation continues.
2.  If the workflow stage is `Todo`, change its label to `status:in-progress`; otherwise leave the current stage unchanged.
3.  Load the existing workpad comment and treat it as the active execution checklist.
    - Edit it liberally whenever reality changes (scope, risks, validation approach, discovered tasks).
4.  Implement against the hierarchical TODOs and keep the comment current:
    - Check off completed items.
    - Add newly discovered items in the appropriate section.
    - Keep parent/child structure intact as scope evolves.
    - Update the workpad immediately after each meaningful milestone (for example: reproduction complete, code change landed, validation run, review feedback addressed).
    - Never leave completed work unchecked in the plan.
    - For tickets that started as `Todo` with an attached PR, run the full PR feedback sweep protocol immediately after kickoff and before new feature work.
5.  As the coding agent, run validation/tests required for the scope before requesting independent verification.
    - Mandatory gate: execute all ticket-provided `Validation`/`Test Plan`/ `Testing` requirements when present; treat unmet items as incomplete work.
    - Prefer a targeted proof that directly demonstrates the behaviour you changed.
    - You may make temporary local proof edits to validate assumptions (for example: tweak a local build input for `make`, or hardcode a UI account / response path) when this increases confidence.
    - Revert every temporary proof edit before commit/push.
    - Document these temporary proof steps and outcomes in the workpad `Validation`/`Notes` sections so reviewers can follow the evidence.
    - For CLI behaviour changes, exercise the affected command in a disposable repository and record the expected and observed result. Use runtime or media tools only when applicable and available.
    - Run the mandatory RSpec, full-project line/branch coverage, and independent specification verification gates above before declaring validation complete.
6.  Re-check all acceptance criteria and close any gaps. Give the independent verifier the final working-tree diff as well as the base commit; record the resulting commit SHA without treating a commit of identical reviewed content as a new implementation change.
7.  Before every `git push` attempt, run the required validation and independent review for your scope; if it fails, address issues and rerun until green, then commit and push changes. A blocked checkpoint may be published as a draft PR with explicit failed or unavailable gates, but must not be presented as complete, made ready for review, or merged.
8.  Link the PR from the persistent issue workpad and include `Closes #<issue-number>` in the PR description, targeting `master`.
    - Ensure the GitHub PR has label `symphony` (add it if missing).
9.  Merge latest `origin/master` into branch, resolve conflicts, and rerun checks.
10. Update the workpad comment with final checklist status and validation notes.
    - Mark completed plan/acceptance/validation checklist items as checked.
    - Add final handoff notes (commit + validation summary) in the same workpad comment.
    - Keep the PR URL and independent verification verdict in the same workpad comment.
    - Add a short `### Confusions` section at the bottom when any part of task execution was unclear/confusing, with concise bullets.
    - Do not post any additional completion summary comment.
11. Before moving to `Human Review`, poll PR feedback and checks:
    - Read the PR `Manual QA Plan` comment (when present) and use it to sharpen UI/runtime test coverage for the current change.
    - Run the full PR feedback sweep protocol.
    - Confirm PR checks are passing (green) after the latest changes.
    - Confirm every required ticket-provided validation/test-plan item is explicitly marked complete in the workpad, all RSpec examples pass without pending/skipped examples, full-project line and branch coverage are both 100%, and the separate verifier returned `PASS` for the current commit.
    - Repeat this check-address-verify loop until no outstanding comments remain and checks are fully passing.
    - Re-open and refresh the workpad before state transition so `Plan`, `Acceptance Criteria`, and `Validation` exactly match completed work.
12. Only then move issue to `Human Review`.
    - If blocked, follow the blocked-access procedure and do not claim the quality gates passed or move the task to `Human Review`.
13. For `Todo` tickets that already had a PR attached at kickoff:
    - Ensure all existing PR feedback was reviewed and resolved, including inline review comments (code changes or explicit, justified pushback response).
    - Ensure branch was pushed with any required updates.
    - Then move to `Human Review`.

## Step 3: Human Review and merge handling

1. When the issue is in `Human Review`, do not code or change ticket content.
2. Poll for updates as needed, including GitHub PR review comments from humans and bots.
3. If review feedback requires changes, move the issue to `Rework` and follow the rework flow.
4. If approved, human moves the issue to `Merging`.
5. When the human explicitly authorises merging, rerun required checks as needed, confirm the independent verdict still matches the current commit, and merge the PR into `master` using the available GitHub tool or `gh pr merge`. A label applied by the coding agent is not human approval.
6. After merge is confirmed, close the GitHub issue and remove its workflow status and `symphony` labels.

## Step 4: Rework handling

1. Treat `Rework` as a full approach reset, not incremental patching.
2. Re-read the full issue body and all human comments; explicitly identify what will be done differently this attempt.
3. Keep the existing PR and branch unless the human requests replacement or the PR is already closed/merged.
4. Preserve and update the existing `## Codex Workpad` comment with the findings and revised plan.
5. Resume the feature branch, or create a fresh branch from `origin/master` when replacement is necessary.
6. Start over from the normal kickoff flow:
   - If current issue state is `Todo`, move it to `In Progress`; otherwise keep the current state.
   - Reuse the existing `## Codex Workpad` comment, creating one only if absent.
   - Build a fresh plan/checklist and execute end-to-end.

## Completion bar before Human Review

- Step 1/2 checklist is fully complete and accurately reflected in the single workpad comment.
- Acceptance criteria and required ticket-provided validation items are complete.
- All RSpec examples pass without pending/skipped examples for the latest commit; full-project line and branch coverage are both 100%.
- A separate verifier returned `PASS` against `specs/<feature-directory>/spec.md` and the current commit, with requirement-to-example evidence.
- PR feedback sweep is complete and no actionable comments remain.
- PR checks are green, branch is pushed, and PR is linked on the issue.
- Required PR metadata is present (`symphony` label).
- Applicable CLI runtime checks are complete and recorded.

## Guardrails

- If the branch PR is already closed/merged, do not reuse that branch or prior implementation state for continuation.
- For closed/merged branch PRs, create a new branch from `origin/master` and restart from reproduction/planning as if starting fresh.
- If the workflow stage is `Backlog`, do not implement it; wait for the human to move it to `Todo` and opt it into orchestration.
- Do not edit the issue body/description for planning or progress tracking.
- Use exactly one persistent workpad comment (`## Codex Workpad`) per issue.
- If one GitHub editing interface is unavailable, try another configured GitHub tool or authenticated `gh api` before reporting blocked access.
- Temporary proof edits are allowed only for local verification and must be reverted before commit.
- If out-of-scope improvements are found, create a separate GitHub issue with `status:backlog` and without `symphony`, a title, description, acceptance criteria, and links explaining its relationship and dependencies.
- Do not move to `Human Review` unless the `Completion bar before Human Review` is satisfied.
- In `Human Review`, do not make changes; wait and poll.
- If state is terminal (`Done`), do nothing and shut down.
- Keep issue text concise, specific, and reviewer-oriented.
- If blocked and no workpad exists yet, add one blocker comment describing blocker, impact, and next unblock action.

## Workpad template

Use this exact structure for the persistent workpad comment and keep it updated in place throughout execution:

````md
## Codex Workpad

```text
<hostname>:<abs-path>@<short-sha>
```

### Plan

- [ ] 1\. Parent task
  - [ ] 1.1 Child task
  - [ ] 1.2 Child task
- [ ] 2\. Parent task

### Acceptance Criteria

- [ ] Criterion 1
- [ ] Criterion 2

### Validation

- [ ] coding agent: related specs in isolation and coverage of the relevant implementation: `<command>`
- [ ] coding agent: full RSpec suite with zero failures, pending, or skipped examples
- [ ] coding agent: all project Ruby files with 100% line coverage and 100% branch coverage
- [ ] separate verifier: independently rerun related specs, the full suite, and coverage checks
- [ ] separate verifier: `PASS` for `<commit-sha>` and the reviewed working-tree state, with specification-to-RSpec mapping and checks of expectations and missing scenarios

### Notes

- <short progress note with timestamp>

### Confusions

- <only include when something was confusing during execution>
````
