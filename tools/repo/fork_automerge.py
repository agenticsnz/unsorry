"""Land admissible fork prove PRs (ADR-068 / SPEC-068-A §6, ADR-120).

A fork contributor cannot merge or arm auto-merge on their cross-repo PR — they
have no write access to the upstream. This tool, run by the
`fork-automerge-enabler` workflow with the admin `REFRESH_TOKEN`, picks the open
PRs the upstream may safely land: a **cross-repository**, non-draft PR whose title
is a `prove(<goal>):` title (ADR-026), whose diff touches **only** the proof
allow-paths (`library/`, `goals/`, `proof-runs/`, `backlog/`, and a benchmark
suite's `targets/<suite>/_verify/library/{Unsorry/<X>.lean,index/<sha>.aisp}` per
ADR-119 — never the gates, harness, workflows, or a suite's pin), and that does
not already have auto-merge armed. It may also mark its own goal proved in
`benchmark-goals/<goal>.aisp`, if that is the only change to the file (ADR-121).

It then acts on one PR at a time (ADR-120):

  * required gates already green → squash-merge it now, pinned to the head commit
    whose checks and diff were just read, retrying while `main` is moving;
  * otherwise → arm auto-merge, so GitHub merges it once the gates pass (ADR-005).

Arming a batch of already-green PRs does not work: each merge moves `main`, and
GitHub disables auto-merge on the rest with "Base branch was modified".

Soundness is never trusted from the fork — Gate A re-verifies every PR on the
kernel. The merge never uses `--admin`; because branch protection does not bind
admins, the green-gate check here is fail-closed in its own right.

Usage (dry-run unless `--apply`):

  python3 -m tools.repo.fork_automerge --repo owner/name [--apply] [--limit N]

A PR whose files are absent, empty or only partly listed is NOT admissible
(fail-closed: never land a diff we cannot see).
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import time

from tools.repo.dropped_gate_prs import (
    DEFAULT_REQUIRED as REQUIRED_GATES,
    normalize_run_state,
)

#: Merge retries while `main` is moving under us (ADR-120).
BASE_MOVED = "Base branch was modified"
MERGE_ATTEMPTS = 5
RETRY_DELAY_S = 10.0
DEFAULT_LIMIT = 20

_LIST_FIELDS = "number,title,isCrossRepository,isDraft,files,autoMergeRequest"
_VIEW_FIELDS = _LIST_FIELDS + ",state,mergeable,headRefOid,changedFiles,statusCheckRollup"

#: ADR-026 prove title: the type+scope must be the first token.
PROVE_TITLE_RE = re.compile(r"^prove\([^)]+\):")

#: The paths a verified prove PR touches: `submit_pr_tree` adds `library goals
#: proof-runs`, and a queued / seedkit prove branch additionally adds a
#: `backlog/<goal>.md` tracking note (benign markdown, not CODEOWNERS-gated).
#: Anything outside these — a gate, the harness, a workflow, a lakefile — means the
#: PR is NOT a plain proof and must not be armed by this automation (CODEOWNERS
#: also guards them; this is defence in depth).
ALLOW_PREFIXES = ("library/", "goals/", "proof-runs/", "backlog/")

#: ADR-119: a BENCHMARK-goal proof is built in its suite's `_verify` project
#: (ADR-099/ADR-116), so its module and index entry land under
#: `targets/<suite>/_verify/library/` instead of top-level `library/`. Only those
#: two exact shapes are proof paths — a flat `Unsorry/<Name>.lean` module and a
#: content-addressed `index/<sha256>.aisp` entry. Everything else under
#: `targets/` (the suite's lakefile, manifest, toolchain pin, goal statements,
#: suite metadata) stays CODEOWNERS-gated and is never armed by this automation.
SUITE_PROOF_RE = re.compile(
    r"^targets/[A-Za-z0-9][A-Za-z0-9._-]*/_verify/library/"
    r"(?:Unsorry/[A-Za-z0-9_]+\.lean|index/[0-9a-f]{64}\.aisp)$"
)

#: ADR-121: a benchmark obligation still parked in `benchmark-goals/` (ADR-110) has
#: its goal record there, and a proof marks it proved. The path alone is not
#: enough to admit it: `goal_record_ok` reads the change itself.
GOAL_RECORD_RE = re.compile(r"^benchmark-goals/([a-z0-9][a-z0-9-]*)\.aisp$")
SUITE_INDEX_RE = re.compile(
    r"^targets/[A-Za-z0-9][A-Za-z0-9._-]*/_verify/library/index/([0-9a-f]{64})\.aisp$"
)
#: The fields a proof changes in its goal record: open, unproved -> proved by <sha>.
_OPEN_RE = re.compile(r"^  status≜open$", re.M)
_NO_SHA_RE = re.compile(r"^  sha≜∅$", re.M)
_AFF_RE = re.compile(r"^  aff≜(-?[0-9]+)$", re.M)


def _paths(pr: dict) -> list[str]:
    """The changed file paths of a PR (gh returns files as {path, additions, …})."""
    out: list[str] = []
    for entry in pr.get("files") or []:
        if isinstance(entry, dict) and entry.get("path"):
            out.append(entry["path"])
        elif isinstance(entry, str):
            out.append(entry)
    return out


def _allowed(path: str, allow_prefixes) -> bool:
    """A proof path: an allow-prefix, or a benchmark-suite proof path (ADR-119)."""
    if ".." in path.split("/"):
        return False  # never a traversal, whatever the prefix
    return any(path.startswith(prefix) for prefix in allow_prefixes) or bool(
        SUITE_PROOF_RE.match(path)
    )


def within_allow(paths: list[str], allow_prefixes=ALLOW_PREFIXES) -> bool:
    """True iff every path is a proof path (and there is ≥1 path)."""
    return bool(paths) and all(_allowed(p, allow_prefixes) for p in paths)


def goal_record(pr: dict) -> str | None:
    """The `benchmark-goals/` record this PR modifies for its OWN goal, if any.

    Only the record of the goal named in the title counts, and only as a
    modification; any other `benchmark-goals/` path stays outside the allow-list.
    """
    title = re.match(r"^prove\(([^)]+)\):", pr.get("title", ""))
    for entry in pr.get("files") or []:
        if not isinstance(entry, dict) or entry.get("changeType") != "MODIFIED":
            continue
        match = GOAL_RECORD_RE.match(entry.get("path") or "")
        if match and title and match.group(1) == title.group(1):
            return entry["path"]
    return None


def is_admissible(pr: dict, allow_prefixes=ALLOW_PREFIXES) -> bool:
    """Whether the upstream may land this fork PR, judged by its paths (SPEC-068-A §6).

    A PR that also changes its goal record needs `goal_record_ok` as well (ADR-121).
    """
    if not pr.get("isCrossRepository"):
        return False  # only fork PRs need the upstream to arm them
    if pr.get("isDraft"):
        return False  # the author is still working
    if any(isinstance(f, dict) and f.get("changeType") == "RENAMED"
           for f in pr.get("files") or []):
        return False  # gh hides a rename's source path
    if not PROVE_TITLE_RE.match(pr.get("title", "")):
        return False  # only prove PRs (ADR-026); never docs/chore/sourcing
    if pr.get("autoMergeRequest"):
        return False  # already armed
    record = goal_record(pr)
    return within_allow([p for p in _paths(pr) if p != record], allow_prefixes)


def select(prs: list[dict], allow_prefixes=ALLOW_PREFIXES, limit: int | None = None) -> list[int]:
    """The PR numbers to arm, oldest-number first, capped at `limit` if given."""
    nums = sorted(
        pr["number"] for pr in prs if "number" in pr and is_admissible(pr, allow_prefixes)
    )
    return nums[:limit] if limit is not None else nums


def gates_green(pr: dict, required=REQUIRED_GATES) -> bool:
    """True iff every required gate has run on the head and every run succeeded.

    Stricter than GitHub, which also accepts a skipped required check: anything
    short of success is left to auto-merge.
    """
    checks = pr.get("statusCheckRollup") or []
    for gate in required:
        states = [
            normalize_run_state((c.get("status") or "").lower(),
                                (c.get("conclusion") or "").lower())
            for c in checks if c.get("name") == gate
        ]
        if not states or any(state != "success" for state in states):
            return False
    return True


def plan_action(pr: dict) -> str | None:
    """What to do with a freshly viewed PR: "merge", "arm", or None (leave it).

    Admissibility is re-checked here because the view carries the head commit the
    action is pinned to; the diff may have changed since the PR was listed.
    """
    if pr.get("state") != "OPEN" or pr.get("mergeable") == "CONFLICTING":
        return None
    if not pr.get("headRefOid") or not is_admissible(pr):
        return None
    if len(_paths(pr)) != pr.get("changedFiles"):
        return None  # gh lists at most 100 files: part of the diff is unseen
    return "merge" if gates_green(pr) else "arm"


def _gh(args: list[str]) -> subprocess.CompletedProcess:
    return subprocess.run(["gh", *args], capture_output=True, text=True, check=False)


def marked_proved(record: str, sha: str) -> str | None:
    """`record` as a proof with lemma `sha` leaves it, or None if it is not open."""
    aff = _AFF_RE.findall(record)
    if len(aff) != 1 or len(_OPEN_RE.findall(record)) != 1 \
            or len(_NO_SHA_RE.findall(record)) != 1:
        return None
    record = _OPEN_RE.sub("  status≜proved", record)
    record = _NO_SHA_RE.sub(f"  sha≜{sha}", record)
    return _AFF_RE.sub(f"  aff≜{int(aff[0]) + 1}", record)


def _read_file(repo: str, path: str, ref: str | None, run) -> str | None:
    """A file at commit `ref` (default branch if None), or None if unreadable."""
    query = f"?ref={ref}" if ref else ""
    proc = run(["api", "-H", "Accept: application/vnd.github.raw+json",
                f"repos/{repo}/contents/{path}{query}"])
    return proc.stdout if proc.returncode == 0 else None


def goal_record_ok(repo: str, pr: dict, run=_gh) -> bool:
    """Whether the PR's goal-record change, if it has one, only marks it proved.

    Neither required gate reads `benchmark-goals/`, so this does (ADR-121): the
    record at the pinned head must equal the one on the default branch with its
    status, sha and aff moved on, and the sha must be the PR's own suite index
    entry for the same goal. Anything unreadable or different fails closed.
    """
    path = goal_record(pr)
    if path is None:
        return True
    entries = [(p, m.group(1)) for p in _paths(pr) if (m := SUITE_INDEX_RE.match(p))]
    if len(entries) != 1:
        return False
    index_path, sha = entries[0]
    head = pr["headRefOid"]
    index = _read_file(repo, index_path, head, run)
    goal = GOAL_RECORD_RE.match(path).group(1)
    if index is None or f"⟦Ω:Lemma⟧{{sha≜{sha}; goal≜{goal};" not in index:
        return False
    before = _read_file(repo, path, None, run)
    after = _read_file(repo, path, head, run)
    if before is None or after is None:
        return False
    return after == marked_proved(before, sha)


def land(repo: str, number: int, sha: str, action: str,
         run=_gh, sleep=time.sleep) -> bool:
    """Squash-merge (or arm) one PR at exactly `sha`. Never bypasses protection."""
    command = ["pr", "merge", str(number), "--repo", repo, "--squash",
               "--match-head-commit", sha]
    if action == "arm":
        command.append("--auto")
    for attempt in range(1, MERGE_ATTEMPTS + 1):
        proc = run(command)
        if proc.returncode == 0:
            return True
        if BASE_MOVED not in proc.stderr or attempt == MERGE_ATTEMPTS:
            break
        sleep(RETRY_DELAY_S)
    print(f"::warning::could not {action} #{number}: {proc.stderr.strip()}")
    return False


def run_enabler(repo: str, limit: int, apply: bool,
                run=_gh, sleep=time.sleep) -> int:
    """Act on up to `limit` admissible fork PRs, one at a time, oldest first."""
    listed = run(["pr", "list", "--repo", repo, "--state", "open",
                  "--limit", "200", "--json", _LIST_FIELDS])
    if listed.returncode != 0:
        print(f"::error::could not list pull requests: {listed.stderr.strip()}")
        return 1

    acted = landed = 0
    for number in select(json.loads(listed.stdout)):
        if acted >= limit:
            break
        viewed = run(["pr", "view", str(number), "--repo", repo,
                      "--json", _VIEW_FIELDS])
        if viewed.returncode != 0:
            print(f"::warning::could not view #{number}: {viewed.stderr.strip()}")
            continue
        pr = json.loads(viewed.stdout)
        action = plan_action(pr)
        if action is None:
            continue
        if not goal_record_ok(repo, pr, run=run):
            print(f"::warning::skipping #{number}: its benchmark-goals change is "
                  "not a plain open -> proved update; merge it by hand")
            continue
        acted += 1
        if not apply:
            print(f"would {action} #{number}")
        elif land(repo, number, pr["headRefOid"], action, run=run, sleep=sleep):
            landed += 1
            print(f"{'merged' if action == 'merge' else 'armed'} #{number}")
    print(f"fork enabler: {acted} actionable, {landed} merged or armed"
          f"{'' if apply else ' (dry-run)'}")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="python3 -m tools.repo.fork_automerge",
        description="Merge or arm admissible fork prove PRs, one at a time.")
    parser.add_argument("--repo", required=True, help="owner/name")
    parser.add_argument("--apply", action="store_true", help="act (default: dry-run)")
    parser.add_argument("--limit", type=int, default=DEFAULT_LIMIT,
                        help="max PRs to act on per run")
    args = parser.parse_args(argv)
    return run_enabler(args.repo, limit=max(0, args.limit), apply=args.apply)


if __name__ == "__main__":
    raise SystemExit(main())
