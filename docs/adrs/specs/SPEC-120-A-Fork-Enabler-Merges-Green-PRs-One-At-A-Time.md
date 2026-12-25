# SPEC-120-A: The Fork Enabler Merges Green PRs One At A Time

Implements: [ADR-120](../ADR-120-Fork-Enabler-Merges-Green-PRs-One-At-A-Time.md) · Status: Proposed · Updated: 2026-12-25

## Behaviour

`python3 -m tools.repo.fork_automerge --repo owner/name [--apply] [--limit N]`

1. List open PRs and keep the admissible ones (below), oldest first.
2. For each, until `N` (default 20) have been acted on:
   - view the PR again, for its head commit, diff, state and checks;
   - plan `merge`, `arm`, or nothing (`plan_action`);
   - without `--apply`, only report the plan.

| Plan | When | Command |
|------|------|---------|
| nothing | not open, conflicting, no longer admissible, or the file list is shorter than `changedFiles` | none |
| `merge` | every `gate-a` and `gate-b` run on the head succeeded, and each exists | `gh pr merge N --squash --match-head-commit SHA` |
| `arm` | anything else | the same, plus `--auto` |

`--admin` is never passed.

A command that fails with `Base branch was modified` is retried after 10 s, at most 5 attempts
in all. Any other failure is not retried. Either way a `::warning::` is printed and the run
moves on to the next PR. A failure to list PRs exits 1.

## Admissibility

SPEC-068-A §6 as amended by [SPEC-119-A](SPEC-119-A-Fork-Enabler-Arms-Benchmark-Suite-Proof-Paths.md),
and also: not a draft, and no file with change type `RENAMED`. A PR that marks its goal
proved in `benchmark-goals/` follows
[SPEC-121-A](SPEC-121-A-Fork-Enabler-Accepts-Goal-Proved-Updates.md).

## Workflow

`.github/workflows/fork-automerge-enabler.yml` runs on `workflow_run` (`gate-a` completed), on
the `*/15` cron, and on dispatch. It checks out `main`. With `REFRESH_TOKEN` unset it runs
without `--apply`. One run at a time (`concurrency`, not cancelled).

## Verification

`pytest tools/repo/tests/test_fork_automerge.py -q`
