from datetime import datetime, timezone

from tools.repo import stale_runs

NOW = datetime(2026, 6, 18, 18, 30, tzinfo=timezone.utc)


def _ago(minutes):
    from datetime import timedelta
    return (NOW - timedelta(minutes=minutes)).strftime("%Y-%m-%dT%H:%M:%SZ")


def test_in_progress_zombie_is_stale():
    # 6h in_progress (the real zombie shape) is stale.
    assert stale_runs.is_stale("in_progress", _ago(360), NOW, 90, 180) is True


def test_in_progress_normal_run_is_not_stale():
    # A ~15 min run mid-flight is NOT touched.
    assert stale_runs.is_stale("in_progress", _ago(15), NOW, 90, 180) is False


def test_in_progress_just_under_limit_kept():
    assert stale_runs.is_stale("in_progress", _ago(89), NOW, 90, 180) is False
    assert stale_runs.is_stale("in_progress", _ago(91), NOW, 90, 180) is True


def test_queued_briefly_is_not_stale():
    # Legitimate queueing (waiting for a runner) must never be cancelled.
    assert stale_runs.is_stale("queued", _ago(45), NOW, 90, 180) is False


def test_queued_abandoned_is_stale():
    # Queued for hours = the runner will never come; abandon it.
    assert stale_runs.is_stale("queued", _ago(240), NOW, 90, 180) is True


def test_completed_status_never_stale():
    assert stale_runs.is_stale("completed", _ago(999), NOW, 90, 180) is False


def test_age_minutes():
    assert round(stale_runs.age_minutes(_ago(90), NOW)) == 90


def test_backlogged_queued_run_not_killed_by_default():
    # Under a backlog a run can queue for hours legitimately; the default must
    # NOT cancel it (cancelling only forces a re-run, frees no runner).
    assert stale_runs.is_stale("queued", _ago(600), NOW, 60, 10_000_000) is False


def test_in_progress_zombie_caught_at_60():
    assert stale_runs.is_stale("in_progress", _ago(75), NOW, 60, 10_000_000) is True



def test_rerun_attempt_aged_from_its_own_start_not_run_creation():
    # A re-run (or a fork run approved days later) keeps the run's original
    # createdAt, but its live attempt started minutes ago. Ageing it from
    # createdAt reaps a healthy attempt within one sweep — observed on #7217,
    # whose re-run was cancelled at "9861m" two minutes after it started.
    run = {"createdAt": _ago(9861), "startedAt": _ago(2)}
    assert stale_runs.attempt_started_at(run) == _ago(2)
    assert stale_runs.is_stale("in_progress", stale_runs.attempt_started_at(run),
                               NOW, 180, 10_000_000) is False


def test_zombie_attempt_still_reaped_by_start_time():
    run = {"createdAt": _ago(9861), "startedAt": _ago(240)}
    assert stale_runs.is_stale("in_progress", stale_runs.attempt_started_at(run),
                               NOW, 180, 10_000_000) is True


def test_attempt_start_falls_back_to_created_at_without_started_at():
    assert stale_runs.attempt_started_at({"createdAt": _ago(90)}) == _ago(90)
    assert stale_runs.attempt_started_at(
        {"createdAt": _ago(90), "startedAt": ""}) == _ago(90)
