"""Tests for the fork auto-merge enabler selector (ADR-068 / SPEC-068-A §6)."""
from __future__ import annotations

import json
import subprocess

from tools.repo import fork_automerge as fa


def _pr(number=1, title="prove(g): t by alice", cross=True, files=None, armed=None):
    return {
        "number": number,
        "title": title,
        "isCrossRepository": cross,
        "files": files if files is not None else [{"path": "library/Unsorry/G.lean"}],
        "autoMergeRequest": armed,
    }


def test_admissible_fork_prove_pr():
    assert fa.is_admissible(_pr())


def test_admissible_fork_prove_pr_with_backlog_note():
    # A queued / seedkit prove PR adds a backlog/<goal>.md tracking note alongside
    # the proof; it must still be admissible (mirrors finalization_recovery).
    assert fa.is_admissible(_pr(files=[
        {"path": "backlog/g.md"},
        {"path": "goals/g.lean"},
        {"path": "library/Unsorry/G.lean"},
        {"path": "proof-runs/g.aisp"},
    ]))


def test_non_fork_pr_excluded():
    # A same-repo (write-access) prove PR arms its own auto-merge; the enabler
    # only handles cross-repo fork PRs.
    assert not fa.is_admissible(_pr(cross=False))


def test_non_prove_title_excluded():
    for title in ("docs: x", "chore(sourcing): y", "fix(swarm): z", "prove-ish(g): n"):
        assert not fa.is_admissible(_pr(title=title)), title


def test_already_armed_excluded():
    assert not fa.is_admissible(_pr(armed={"enabledAt": "2026-06-17T00:00:00Z"}))


def test_files_outside_allow_paths_excluded():
    # The trust-bearing surfaces: a fork PR touching any of them is never armed.
    for bad in (
        ".github/workflows/gate-a.yml",
        "swarm/agent.sh",
        "tools/gate_b/config.py",
        "lakefile.toml",
        "lean-toolchain",
    ):
        files = [{"path": "library/Unsorry/G.lean"}, {"path": bad}]
        assert not fa.is_admissible(_pr(files=files)), bad


def test_proof_tree_paths_allowed():
    files = [
        {"path": "library/Unsorry/G.lean"},
        {"path": "library/index/abc123.aisp"},
        {"path": "goals/g.aisp"},
        {"path": "proof-runs/g.alice.run.aisp"},
    ]
    assert fa.is_admissible(_pr(files=files))


SHA = "69d8d028a206c30172ab3c4a5368aea50dc9b98c06dc23eb5a0e63dc8bdf6eed"


def test_benchmark_suite_proof_paths_allowed():
    # ADR-119: a benchmark-goal proof lands in its suite's `_verify` library
    # (ADR-099/ADR-116), not top-level `library/` — the exact shape of #7281.
    files = [
        {"path": "goals/aime-1984-p15.aisp"},
        {"path": "proof-runs/aime-1984-p15.alice.20261202t092400569766z-9f1b8b7a.aisp"},
        {"path": "targets/minif2f-v1/_verify/library/Unsorry/Aime1984P15.lean"},
        {"path": f"targets/minif2f-v1/_verify/library/index/{SHA}.aisp"},
    ]
    assert fa.is_admissible(_pr(files=files))


def test_benchmark_suite_trust_surfaces_excluded():
    # ADR-119: only the suite's proof module + index entry are proof paths. The
    # suite's pin, lake config, statements and anything else under targets/ stay
    # CODEOWNERS-gated and are never armed by the enabler.
    for bad in (
        "targets/minif2f-v1/_verify/lakefile.toml",
        "targets/minif2f-v1/_verify/lake-manifest.json",
        "targets/minif2f-v1/_verify/lean-toolchain",
        "targets/minif2f-v1/goals/aime-1984-p15.lean",
        "targets/minif2f-v1/goals/aime-1984-p15.aisp",
        "targets/minif2f-v1/suite.aisp",
        "targets/minif2f-v1/_verify/library/Unsorry.lean",
        "targets/minif2f-v1/_verify/library/Unsorry/Sub/Deep.lean",
        "targets/minif2f-v1/_verify/library/Unsorry/Aime1984P15.olean",
        "targets/minif2f-v1/_verify/library/index/not-a-sha.aisp",
        "targets/minif2f-v1/_verify/library/index/../../lakefile.toml",
        "targets/_verify/library/Unsorry/X.lean",
    ):
        files = [{"path": "targets/minif2f-v1/_verify/library/Unsorry/G.lean"}, {"path": bad}]
        assert not fa.is_admissible(_pr(files=files)), bad


def test_benchmark_proof_paths_require_prove_title_and_fork():
    files = [{"path": "targets/putnam-v1/_verify/library/Unsorry/Putnam1966A6.lean"}]
    assert fa.is_admissible(_pr(files=files))
    assert not fa.is_admissible(_pr(files=files, title="chore: x"))
    assert not fa.is_admissible(_pr(files=files, cross=False))


def test_empty_files_fail_closed():
    # A diff we cannot see is never armed.
    assert not fa.is_admissible(_pr(files=[]))


def test_select_orders_and_limits():
    prs = [
        _pr(number=30),
        _pr(number=10),
        _pr(number=20, title="docs: x"),          # excluded
        _pr(number=40, cross=False),              # excluded
    ]
    assert fa.select(prs) == [10, 30]
    assert fa.select(prs, limit=1) == [10]
    assert fa.select(prs, limit=0) == []


def test_path_traversal_excluded_even_under_allow_prefix():
    # A `..` segment must never let a diff escape the proof paths via a prefix.
    for bad in ("library/../swarm/agent.sh", "goals/../.github/workflows/gate-a.yml"):
        assert not fa.is_admissible(_pr(files=[{"path": bad}])), bad


def test_draft_excluded():
    # `gh pr merge` rejects a draft, and a draft must not use up a --limit slot.
    assert not fa.is_admissible(dict(_pr(), isDraft=True))


def test_renamed_file_excluded():
    # gh reports only a rename's destination, so a trust-bearing file moved into
    # a proof path would otherwise look like a plain proof.
    files = [{"path": "backlog/g.md", "changeType": "RENAMED"}]
    assert not fa.is_admissible(_pr(files=files))


# --- ADR-120: merge green PRs one at a time, arm the rest ---------------------

SHA_HEAD = "c" * 40


def _check(name, conclusion="SUCCESS", status="COMPLETED"):
    return {"name": name, "status": status, "conclusion": conclusion}


GREEN = (_check("gate-a"), _check("gate-b"))


def _view(number=1, checks=GREEN, **over):
    """A PR as `gh pr view` returns it, immediately before the enabler acts."""
    pr = _pr(number=number)
    pr.update(state="OPEN", isDraft=False, mergeable="MERGEABLE",
              headRefOid=SHA_HEAD, changedFiles=len(pr["files"]),
              statusCheckRollup=list(checks))
    pr.update(over)
    return pr


def test_gates_green():
    assert fa.gates_green(_view())
    # An advisory check does not matter (agent-lint is not required).
    assert fa.gates_green(_view(checks=GREEN + (_check("agent-lint", "FAILURE"),)))


def test_gates_not_green_fails_closed():
    for checks in (
        (),
        (_check("gate-a"),),                                    # gate-b absent
        (_check("gate-a", "FAILURE"), _check("gate-b")),
        (_check("gate-a", "SKIPPED"), _check("gate-b")),
        (_check("gate-a", "", "IN_PROGRESS"), _check("gate-b")),
        GREEN + (_check("gate-a", "FAILURE"),),                 # any bad run
    ):
        assert not fa.gates_green(_view(checks=checks)), checks


def test_plan_merges_green_and_arms_pending():
    assert fa.plan_action(_view()) == "merge"
    pending = (_check("gate-a", "", "QUEUED"), _check("gate-b"))
    assert fa.plan_action(_view(checks=pending)) == "arm"


def test_plan_leaves_unactionable_prs_alone():
    for over in (
        {"state": "MERGED"},
        {"mergeable": "CONFLICTING"},
        {"headRefOid": ""},
        {"isDraft": True},
        {"autoMergeRequest": {"enabledAt": "x"}},
        {"title": "chore: x"},
        {"changedFiles": 101},   # gh truncated the file list: unseen diff
        {"changedFiles": None},
    ):
        assert fa.plan_action(_view(**over)) is None, over


class FakeGh:
    """Test double for the `gh` CLI: records calls, replays queued results."""

    def __init__(self, views=(), merge_errors=None, listed=None, list_error=None,
                 contents=None):
        self.views = {v["number"]: v for v in views}
        self.listed = listed if listed is not None else list(self.views.values())
        self.merge_errors = {k: list(v) for k, v in (merge_errors or {}).items()}
        self.list_error = list_error
        self.merges = []
        self.contents = contents or {}   # {(path, ref or None): text}

    def __call__(self, args):
        def done(code=0, out="", err=""):
            return subprocess.CompletedProcess(args, code, out, err)

        if args[:2] == ["pr", "list"]:
            if self.list_error:
                return done(1, err=self.list_error)
            return done(out=json.dumps(self.listed))
        if args[0] == "api":
            path, _, ref = args[-1].partition("/contents/")[2].partition("?ref=")
            text = self.contents.get((path, ref or None))
            return done(1, err="HTTP 404") if text is None else done(out=text)
        number = int(args[2])
        if args[:2] == ["pr", "view"]:
            return done(out=json.dumps(self.views[number]))
        self.merges.append(args)
        errors = self.merge_errors.get(number)
        if errors:
            return done(1, err=errors.pop(0))
        return done()


MOVED = "GraphQL: Base branch was modified. Review and try the merge again."


def _run(gh, limit=20, apply=True):
    slept = []
    rc = fa.run_enabler("o/r", limit=limit, apply=apply, run=gh, sleep=slept.append)
    return rc, slept


def test_green_pr_is_merged_pinned_to_the_checked_head():
    gh = FakeGh([_view(number=5)])
    assert _run(gh)[0] == 0
    assert gh.merges == [["pr", "merge", "5", "--repo", "o/r", "--squash",
                          "--match-head-commit", SHA_HEAD]]


def test_pending_pr_is_armed():
    gh = FakeGh([_view(number=5, checks=())])
    assert _run(gh)[0] == 0
    assert gh.merges == [["pr", "merge", "5", "--repo", "o/r", "--squash",
                          "--match-head-commit", SHA_HEAD, "--auto"]]


def test_never_uses_admin_bypass():
    gh = FakeGh([_view(number=5), _view(number=6, checks=())])
    _run(gh)
    assert gh.merges and not any("--admin" in call for call in gh.merges)


def test_base_moved_is_retried():
    gh = FakeGh([_view(number=5)], merge_errors={5: [MOVED, MOVED]})
    rc, slept = _run(gh)
    assert rc == 0
    assert len(gh.merges) == 3
    assert slept == [fa.RETRY_DELAY_S, fa.RETRY_DELAY_S]


def test_base_moved_retry_is_bounded(capsys):
    gh = FakeGh([_view(number=5)], merge_errors={5: [MOVED] * 50})
    assert _run(gh)[0] == 0
    assert len(gh.merges) == fa.MERGE_ATTEMPTS
    assert "::warning::could not merge #5" in capsys.readouterr().out


def test_other_failure_is_not_retried_and_the_batch_continues():
    gh = FakeGh([_view(number=5), _view(number=6)],
                merge_errors={5: ["Head branch was modified"]})
    rc, slept = _run(gh)
    assert rc == 0 and slept == []
    assert [call[2] for call in gh.merges] == ["5", "6"]


def test_head_changed_since_listing_is_rechecked():
    # The list said "admissible"; the fresh view shows a new, untrusted diff.
    moved = _view(number=5, files=[{"path": "swarm/agent.sh"}])
    gh = FakeGh([moved], listed=[_pr(number=5)])
    assert _run(gh)[0] == 0
    assert gh.merges == []


def test_limit_counts_actions_not_skips():
    views = [_view(number=1, mergeable="CONFLICTING"), _view(number=2), _view(number=3)]
    gh = FakeGh(views)
    _run(gh, limit=1)
    assert [call[2] for call in gh.merges] == ["2"]


def test_dry_run_merges_nothing(capsys):
    gh = FakeGh([_view(number=5)])
    assert _run(gh, apply=False)[0] == 0
    assert gh.merges == []
    assert "would merge #5" in capsys.readouterr().out


def test_list_failure_fails_the_run():
    gh = FakeGh(list_error="HTTP 502")
    assert _run(gh)[0] == 1
    assert gh.merges == []


def test_cli_defaults_to_dry_run(monkeypatch):
    seen = {}

    def fake(repo, limit, apply):
        seen.update(repo=repo, limit=limit, apply=apply)
        return 0

    monkeypatch.setattr(fa, "run_enabler", fake)
    assert fa.main(["--repo", "o/r"]) == 0
    assert seen == {"repo": "o/r", "limit": 20, "apply": False}
    assert fa.main(["--repo", "o/r", "--apply", "--limit", "3"]) == 0
    assert seen == {"repo": "o/r", "limit": 3, "apply": True}


# --- ADR-121: a proof may mark its own benchmark goal proved ------------------

RECORD = "benchmark-goals/apmo-1991-p2.aisp"
MODULE = "targets/combibench-v1/_verify/library/Unsorry/Apmo1991P2.lean"
INDEX = f"targets/combibench-v1/_verify/library/index/{SHA}.aisp"

OPEN_RECORD = """\
𝔸5.1.goal.apmo-1991-p2@2026-06-24
γ≔unsorry.goal
⟦Ω:Goal⟧{
  id≜apmo-1991-p2
  phase≜prove
  status≜open
  difficulty≜4
}
⟦Λ:Artifact⟧{
  lean≜benchmark-goals/apmo-1991-p2.lean
  sha≜∅
  aff≜-20
}
"""
PROVED_RECORD = (OPEN_RECORD.replace("status≜open", "status≜proved")
                 .replace("sha≜∅", f"sha≜{SHA}").replace("aff≜-20", "aff≜-19"))
INDEX_ENTRY = (f"γ≔unsorry.lemma.index\n⟦Ω:Lemma⟧{{sha≜{SHA}; "
               "goal≜apmo-1991-p2; name≜apmo_1991_p2}\n")


def _goal_pr(record=RECORD, change="MODIFIED", title="prove(apmo-1991-p2): x",
             files=None, **over):
    """The shape of #7412: a proof plus its goal record."""
    files = files or [
        {"path": record, "changeType": change},
        {"path": MODULE, "changeType": "ADDED"},
        {"path": INDEX, "changeType": "ADDED"},
    ]
    return _view(number=7412, title=title, files=files, changedFiles=len(files), **over)


def _goal_gh(pr, before=OPEN_RECORD, after=PROVED_RECORD, index=INDEX_ENTRY):
    return FakeGh([pr], contents={
        (RECORD, None): before, (RECORD, SHA_HEAD): after, (INDEX, SHA_HEAD): index})


def test_goal_marked_proved_is_merged():
    gh = _goal_gh(_goal_pr())
    assert _run(gh)[0] == 0
    assert [call[2] for call in gh.merges] == ["7412"]


def test_goal_marked_proved_is_armed_while_gates_run():
    gh = _goal_gh(_goal_pr(checks=()))
    _run(gh)
    assert len(gh.merges) == 1 and "--auto" in gh.merges[0]


def test_other_benchmark_goals_paths_excluded():
    for over in (
        {"record": "benchmark-goals/apmo-1991-p2.lean"},       # the statement
        {"record": "benchmark-goals/apmo-1993-p5.aisp"},       # another goal
        {"record": "benchmark-goals/sub/apmo-1991-p2.aisp"},
        {"change": "ADDED"},
        {"change": "DELETED"},
        {"change": None},
        {"title": "prove(apmo-1993-p5): x"},
    ):
        assert not fa.is_admissible(_goal_pr(**over)), over


def test_statement_change_alongside_the_record_excluded():
    files = _goal_pr()["files"] + [
        {"path": "benchmark-goals/apmo-1991-p2.lean", "changeType": "MODIFIED"}]
    assert not fa.is_admissible(_goal_pr(files=files))


def test_any_other_record_edit_is_not_merged(capsys):
    other = "e" * 64
    for after in (
        PROVED_RECORD.replace("difficulty≜4", "difficulty≜9"),
        PROVED_RECORD.replace("lean≜benchmark-goals/apmo-1991-p2", "lean≜goals/easy"),
        PROVED_RECORD.replace("aff≜-19", "aff≜999"),
        PROVED_RECORD.replace(SHA, other),
        PROVED_RECORD.replace("status≜proved", "status≜open"),
        PROVED_RECORD + "extra≜1\n",
        OPEN_RECORD,
        None,                                                  # unreadable
    ):
        gh = _goal_gh(_goal_pr(), after=after)
        assert _run(gh)[0] == 0
        assert gh.merges == [], after
        assert "::warning::skipping #7412" in capsys.readouterr().out


def test_record_that_is_not_open_on_main_is_not_merged():
    for before in (PROVED_RECORD, OPEN_RECORD.replace("open", "refuted"), None):
        gh = _goal_gh(_goal_pr(), before=before)
        _run(gh)
        assert gh.merges == [], before


def test_record_needs_exactly_one_matching_index_entry():
    for index in (INDEX_ENTRY.replace("goal≜apmo-1991-p2;", "goal≜apmo-1991-p20;"), None):
        gh = _goal_gh(_goal_pr(), index=index)
        _run(gh)
        assert gh.merges == [], index
    base = _goal_pr()["files"]
    second = {"path": INDEX.replace(SHA, "e" * 64), "changeType": "ADDED"}
    for files in (base[:2], base + [second]):
        gh = _goal_gh(_goal_pr(files=files))
        _run(gh)
        assert gh.merges == []


def test_skipped_record_does_not_use_a_limit_slot():
    gh = _goal_gh(_goal_pr(), after=OPEN_RECORD)
    later = _view(number=7413)
    gh.views[7413] = later
    gh.listed.append(later)
    _run(gh, limit=1)
    assert [call[2] for call in gh.merges] == ["7413"]
