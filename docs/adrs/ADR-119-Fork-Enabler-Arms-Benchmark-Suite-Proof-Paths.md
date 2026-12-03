# ADR-119: The Fork Auto-Merge Enabler Arms Benchmark-Suite Proof Paths

| Field | Value |
|-------|-------|
| **Decision ID** | ADR-119 |
| **Initiative** | volunteer-scale orchestration / fork onramp (ADR-068) × benchmark suites (M8) |
| **Proposed By** | unsorry maintainers |
| **Date** | 2026-12-03 |
| **Status** | Proposed |
| **Amends** | [ADR-068](ADR-068-Fork-Native-Contribution-Mode.md) (SPEC-068-A §6 selection) |

## Context

[ADR-068](ADR-068-Fork-Native-Contribution-Mode.md) lands fork proofs hands-off: a fork
cannot arm auto-merge on its own cross-repo PR, so the upstream `fork-automerge-enabler`
workflow arms it on **admissible** fork prove PRs. Admissibility (`tools/repo/fork_automerge.py`)
is a path allow-list — `library/`, `goals/`, `proof-runs/`, `backlog/` — chosen so the enabler
never arms a PR touching a trust-bearing (CODEOWNERS) surface.

The allow-list predates the benchmark suites. Since [ADR-099](ADR-099-Per-Suite-Mathlib-Pin-For-Benchmark-Ingestion.md)
and [ADR-116](ADR-116-Suite-Aware-Decomposition.md), a **benchmark-goal** proof is built at its
suite's pin in `targets/<suite>/_verify`, so its module and index entry land at
`targets/<suite>/_verify/library/Unsorry/<X>.lean` and
`targets/<suite>/_verify/library/index/<sha>.aisp` — not top-level `library/`. Those paths fall
outside the allow-list, so **every** fork benchmark proof is rejected by the enabler and
strands with green gates until a maintainer merges it by hand.

On 2026-12-03 this had stranded 49 of 50 open prove PRs (all minif2f-v1 / putnam-v1 fork
proofs, gates green). Their count also held the ADR-058 submission governor above its
open-prove-PR cap, pausing the queue dispatcher for everyone.

`/targets/` is CODEOWNERS-owned because a suite's **statements and pin** — `goals/`, the
`_verify` lakefile, manifest and toolchain — define what a benchmark proof means. The proof
module and the content-addressed index entry do not: Gate A's `gate-a-benchmark` leg
re-verifies them at the suite pin (`--wfail`, forbidden tokens, statement binding) exactly as
the top-level `library/` proofs are re-verified.

## WH(Y) Decision Statement

**In the context of** the ADR-068 fork auto-merge enabler, whose path allow-list was written
before benchmark proofs moved into `targets/<suite>/_verify/library/` (ADR-099/ADR-116),

**facing** every fork benchmark proof being rejected as inadmissible and stranding with green
gates, which in turn parks the ADR-058 governor and pauses the queue dispatcher,

**we decided for** admitting exactly two additional path shapes — a flat
`targets/<suite>/_verify/library/Unsorry/<Name>.lean` module and a
`targets/<suite>/_verify/library/index/<sha256>.aisp` entry — matched by an anchored regex,
plus rejecting any path with a `..` segment under every allow rule,

**and neglected** (a) adding `targets/` as a prefix, which would let the enabler arm a fork PR
that changes a suite's pin, lake config or goal statements; (b) dropping `/targets/` from
CODEOWNERS, which removes the human gate on those statement surfaces too; (c) keeping manual
maintainer merges, which is what stranded 49 PRs and stalled the dispatcher,

**to achieve** the ADR-068 "fork → `run.sh` → automatic" route for benchmark goals, the same as
for organic goals, without widening what a fork can change unreviewed beyond kernel-verified
proof artifacts,

**accepting that** the enabler now arms PRs touching a CODEOWNERS-owned directory. This is
bounded to proof artifacts Gate A re-verifies at the suite pin; any PR that also touches a
suite's pin, config, statements or metadata stays inadmissible and needs a code owner.

## Options Considered

| Option | Outcome |
|--------|---------|
| Narrow regex for the two suite proof shapes (chosen) | Unblocks fork benchmark proofs; suite trust surfaces stay gated. |
| `targets/` prefix | Rejected — arms changes to suite pins and statements. |
| Remove `/targets/` from CODEOWNERS | Rejected — removes review on statement surfaces. |
| Status quo (manual merge) | Rejected — strands proofs, parks the governor. |

## Dependencies

| Relationship | ADR | Note |
|--------------|-----|------|
| Amends | ADR-068 | Enabler selection (SPEC-068-A §6). |
| Depends on | ADR-099, ADR-116 | Where benchmark proofs live. |
| Relates to | ADR-019 | CODEOWNERS trust-bearing surfaces. |
| Relates to | ADR-058 | Governor parked by stranded open prove PRs. |

## References

| Reference ID | Title | Type | Location |
|--------------|-------|------|----------|
| REF-1 | Fork enabler benchmark-suite proof paths spec | Specification | specs/SPEC-119-A-Fork-Enabler-Arms-Benchmark-Suite-Proof-Paths.md |
| REF-2 | Fork-native contribution mode spec | Specification | specs/SPEC-068-A-Fork-Native-Contribution-Mode.md |
| REF-3 | Last manually-merged stranded fork benchmark proof | PR | <https://github.com/agenticsnz/unsorry/pull/7230> |

## Status History

| Status | Approver | Date |
|--------|----------|------|
| Proposed | unsorry maintainers | 2026-12-03 |
