# ADR-120: The Fork Enabler Merges Green PRs One At A Time

| Field | Value |
|-------|-------|
| **Decision ID** | ADR-120 |
| **Initiative** | volunteer-scale orchestration / fork onramp (ADR-068) |
| **Proposed By** | unsorry maintainers |
| **Date** | 2026-12-07 |
| **Status** | Proposed |
| **Amends** | [ADR-068](ADR-068-Fork-Native-Contribution-Mode.md) (SPEC-068-A §6 action) |

## Context

[ADR-068](ADR-068-Fork-Native-Contribution-Mode.md) has the `fork-automerge-enabler` workflow
arm auto-merge on each admissible fork prove PR. It armed up to 20 back to back, on a
`*/15` cron.

By the time the job runs, most of those PRs already have green gates, so arming merges them
at once. Each merge moves `main`, and GitHub then fails the next merge with
`Base branch was modified` (`parent_mismatch`) and **disables auto-merge** on that PR. GitHub
also runs the cron hours apart under load (observed 6–9 h), so each failed arming waited that
long for another try.

On 2026-12-07 20 sound fork proofs with green gates were open. Several had been armed and
disarmed more than once. All 20 were merged by hand, one at a time, with a single retry.

## WH(Y) Decision Statement

**In the context of** the ADR-068 fork enabler landing a batch of fork prove PRs whose gates
are usually already green,

**facing** each merge moving `main` and GitHub disabling auto-merge on the PRs armed behind it,
with the next attempt hours away,

**we decided for** acting on one PR at a time: squash-merge it directly when `gate-a` and
`gate-b` have succeeded on its head (pinned with `--match-head-commit`, retried a bounded number
of times while the base is moving), arm auto-merge otherwise, and run on every `gate-a`
completion as well as on the cron,

**and neglected** (a) pacing the arming with a delay, which only narrows the race; (b) requiring
branches to be up to date, which serialises every PR behind a rebase and a fresh Gate A run;
(c) a GitHub merge queue, which changes how every PR merges and needs the required workflows to
handle `merge_group`; (d) triggering on the cron alone, which GitHub throttles,

**to achieve** green fork proofs landing in the same pass that finds them,

**accepting that** the enabler now performs merges itself, with an admin token, on a repository
whose branch protection does not bind admins. The tool therefore checks the gates itself and
fails closed, never passes `--admin`, and pins the merge to the head it checked.

## Consequences

- A gate counts as green only when every run of that check on the head succeeded. A skipped
  or repeated failing run sends the PR to auto-merge instead.
- Admissibility is re-checked on the same read that supplies the pinned head.
- It is also tightened, because a direct merge leaves no later step to catch a bad selection:
  drafts, renamed files and PRs whose file list `gh` truncates (over 100 files) are excluded.
- `workflow_run` jobs carry secrets, so the workflow checks out `main` only.
- The ADR-105 janitor still arms same-repo PRs in a loop. It runs on every `gate-a`
  completion, so it recovers on its own, and it is unchanged here.

## Dependencies

| Relationship | ADR | Note |
|--------------|-----|------|
| Amends | ADR-068 | What the enabler does with an admissible PR. |
| Depends on | ADR-005 | Required gates gate every merge. |
| Relates to | ADR-119 | Which paths are admissible. |
| Relates to | ADR-105 | Same-repo counterpart. |
| Relates to | ADR-019 | CODEOWNERS trust-bearing surfaces. |

## References

| Reference ID | Title | Type | Location |
|--------------|-------|------|----------|
| REF-1 | Fork enabler merge sequencing spec | Specification | specs/SPEC-120-A-Fork-Enabler-Merges-Green-PRs-One-At-A-Time.md |
| REF-2 | A fork proof disarmed twice by `parent_mismatch` | PR | <https://github.com/agenticsnz/unsorry/pull/7334> |

## Status History

| Status | Approver | Date |
|--------|----------|------|
| Proposed | unsorry maintainers | 2026-12-07 |
