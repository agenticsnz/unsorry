# ADR-121: The Fork Enabler Accepts Goal-Proved Updates In benchmark-goals

| Field | Value |
|-------|-------|
| **Decision ID** | ADR-121 |
| **Initiative** | volunteer-scale orchestration / fork onramp (ADR-068) × benchmark suites (M8) |
| **Proposed By** | unsorry maintainers |
| **Date** | 2026-12-25 |
| **Status** | Proposed |
| **Amends** | [ADR-119](ADR-119-Fork-Enabler-Arms-Benchmark-Suite-Proof-Paths.md) (admissible paths) |

## Context

A prove PR marks its goal proved. For a goal in `goals/` the fork enabler allows that. A
benchmark obligation that has not been queued yet has its record in `benchmark-goals/`
(ADR-110), which is not on the enabler's allow-list.

#7412 (`apmo-1991-p2`) is the first proof of such a goal. Gate A and Gate B passed, but the
enabler skips it on every run, without a message.

`benchmark-goals/` also holds the goal statements (`<goal>.lean`), and neither required gate
reads the records there.

## WH(Y) Decision Statement

**In the context of** the fork enabler landing proofs of benchmark goals,

**facing** proofs of goals still in `benchmark-goals/` being skipped because they mark the goal
proved there,

**we decided for** admitting a modification of `benchmark-goals/<goal>.aisp` for the goal named
in the PR title, only when the enabler has read the file at the pinned head and found it equal
to the default branch's copy with `status`, `sha` and `aff` moved from open to proved, and the
`sha` is that of the one suite index entry in the PR for the same goal,

**and neglected** (a) adding `benchmark-goals/` as a prefix, which would let a fork PR change a
goal's statement, difficulty or another goal's record; (b) admitting the `.aisp` path without
reading it, which leaves the record unchecked because the gates do not read it; (c) asking
contributors to leave the record out, which leaves a proved goal marked open; (d) merging these
by hand, which is what the enabler exists to avoid,

**to achieve** benchmark proofs landing without a maintainer wherever the goal record lives,

**accepting that** the enabler makes three extra read-only API calls for such a PR, and that a
record changed in any other way still waits for a hand merge.

## Consequences

- The checks fail closed: an unreadable file, or a goal no longer open on `main`, is skipped.
- A skipped record prints a `::warning::`, so the PR no longer strands without a message.

## Dependencies

| Relationship | ADR | Note |
|--------------|-----|------|
| Amends | ADR-119 | Adds one admissible path, with a content check. |
| Relates to | ADR-120 | The check uses the head commit the merge is pinned to. |
| Relates to | ADR-110 | Why benchmark goal records live in `benchmark-goals/`. |

## References

| Reference ID | Title | Type | Location |
|--------------|-------|------|----------|
| REF-1 | Goal-proved update spec | Specification | specs/SPEC-121-A-Fork-Enabler-Accepts-Goal-Proved-Updates.md |
| REF-2 | First proof of an unqueued benchmark goal | PR | <https://github.com/agenticsnz/unsorry/pull/7412> |

## Status History

| Status | Approver | Date |
|--------|----------|------|
| Proposed | unsorry maintainers | 2026-12-25 |
