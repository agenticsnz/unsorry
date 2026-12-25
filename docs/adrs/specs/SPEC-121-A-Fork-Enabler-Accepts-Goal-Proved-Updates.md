# SPEC-121-A: The Fork Enabler Accepts Goal-Proved Updates In benchmark-goals

Implements: [ADR-121](../ADR-121-Fork-Enabler-Accepts-Goal-Proved-Updates.md) · Status: Proposed · Updated: 2026-12-25

## Behaviour

`tools.repo.fork_automerge` sets one path aside from the allow-list test: `benchmark-goals/<goal>.aisp`,
where `<goal>` is the goal in the `prove(<goal>):` title and the change type is `MODIFIED`
(`goal_record`). Every other path must pass
[SPEC-119-A](SPEC-119-A-Fork-Enabler-Arms-Benchmark-Suite-Proof-Paths.md) as before.

Before acting on such a PR, `goal_record_ok` reads three files through the contents API and
requires all of:

1. exactly one `targets/<suite>/_verify/library/index/<sha>.aisp` path in the PR, whose content
   at the head commit names that `<sha>` and `<goal>`;
2. the record on the default branch has `status≜open`, `sha≜∅` and an integer `aff`;
3. the record at the head commit equals that text with `status≜proved`, `sha≜<sha>` and `aff`
   plus one, and no other difference.

If any fails, or a file cannot be read, the PR is skipped with a `::warning::` and does not
count towards `--limit`. The head commit is the one passed to `--match-head-commit`.

## Verification

`pytest tools/repo/tests/test_fork_automerge.py -q`
