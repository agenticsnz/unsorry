# SPEC-119-A: The Fork Auto-Merge Enabler Arms Benchmark-Suite Proof Paths

Implements: [ADR-119](../ADR-119-Fork-Enabler-Arms-Benchmark-Suite-Proof-Paths.md) · Status: Proposed · Updated: 2026-12-03

## Behaviour

`tools.repo.fork_automerge` treats a changed path as a **proof path** when, and only when:

1. it has no `..` segment, **and**
2. it starts with one of `ALLOW_PREFIXES` (`library/`, `goals/`, `proof-runs/`, `backlog/`),
   **or** it fully matches `SUITE_PROOF_RE`:

   ```
   ^targets/<suite>/_verify/library/(Unsorry/<Name>.lean | index/<64 hex>.aisp)$
   ```

   where `<suite>` is `[A-Za-z0-9][A-Za-z0-9._-]*` and `<Name>` is `[A-Za-z0-9_]+`.

A fork PR is admissible exactly as before (cross-repo, `prove(<goal>):` title, not already
armed, ≥1 changed path), with every path a proof path under the rule above. What the enabler
does with an admissible PR is set by
[SPEC-120-A](SPEC-120-A-Fork-Enabler-Merges-Green-PRs-One-At-A-Time.md); either way nothing
merges before Gate A and Gate B are green.

## Components

### `tools/repo/fork_automerge.py`

- `SUITE_PROOF_RE`: the anchored regex above.
- `_allowed(path, allow_prefixes)`: rejects `..` segments, then the prefix test or `SUITE_PROOF_RE`.
- `within_allow`: all paths `_allowed`, and the list is non-empty (fail-closed unchanged).

## Acceptance

- A PR changing `goals/<g>.aisp`, `proof-runs/<run>.aisp`,
  `targets/minif2f-v1/_verify/library/Unsorry/<X>.lean` and
  `targets/minif2f-v1/_verify/library/index/<sha>.aisp` is admissible (the shape of #7281).
- A PR that also touches any of these stays inadmissible: the suite `_verify` `lakefile.toml`,
  `lake-manifest.json` or `lean-toolchain`; `targets/<suite>/goals/*`; other suite metadata; a
  root `Unsorry.lean`; a nested `Unsorry/<Dir>/<X>.lean`; a non-`.lean` module; a non-sha index
  name; any `..` path.
- Non-fork PRs and non-`prove(...)` titles stay inadmissible.

## Verification

`python3 -m pytest tools/repo/tests/test_fork_automerge.py -q` covers each acceptance line.
Replaying the 2026-12-03 open-PR snapshot through `select` admits the 49 stranded benchmark
proofs plus the one already-admissible draft, and rejects only the malformed-title PR.
