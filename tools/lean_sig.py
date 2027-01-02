"""Lean goal-statement parsing, shared by the agent loop (`swarm/agent.sh`)
and the Gate A statement-binding check (`tools/gate_a`).

A prove goal under goals/ or benchmark-goals/ has an optional preamble, then
`theorem <name> <signature> := by sorry`. These helpers extract the parts the
swarm needs: the content-addressed statement, the theorem name, the CamelCase
module name, and — for the ADR-011 binding obligation — the goal's type as a
closed ∀-expression. Kept dependency-free (stdlib only) so any tool can import
it.
"""
from __future__ import annotations

import hashlib
import re
from pathlib import Path


GOAL_DIRS = ("goals", "benchmark-goals")


def goal_statement_path(root: Path, goal: str, *, suite: bool) -> Path | None:
    """Resolve an indexed statement from the tree root, regardless of proof pin.

    Older suite goals and sub-lemmas remain in goals/. ADR-110 puts newly
    imported statements in benchmark-goals/. An index names a goal by id,
    so a second file must never silently take precedence over the first.
    """
    candidates = (root / directory / f"{goal}.lean" for directory in GOAL_DIRS)
    matches = [path for path in candidates if path.is_file()]
    if len(matches) > 1:
        raise ValueError(f"ambiguous statement for {goal} in goals/ and benchmark-goals/")
    # Only the repo library predates statement binding (e.g. Basic.lean).
    if not matches and suite:
        raise ValueError(f"suite proof for {goal} has no goal statement")
    return matches[0] if matches else None


def camel_name(goal: str) -> str:
    """CamelCase library-module name from a goal id (Id grammar
    `[a-z0-9][a-z0-9-]*`): split on '-', capitalize each part, join.
    `nat-add-comm-thm` → `NatAddCommThm`."""
    parts = [p for p in goal.split("-") if p]
    if not parts:
        raise ValueError(f"empty goal id {goal!r}")
    return "".join(p[:1].upper() + p[1:] for p in parts)


def _decl_body(lean_text: str) -> str:
    """The source with `import`/`--`-comment lines dropped."""
    return "\n".join(
        ln for ln in lean_text.splitlines()
        if not ln.lstrip().startswith(("--", "import"))
    )


def statement(lean_text: str) -> str:
    """Canonical statement string: the `theorem`/`lemma` declaration with the
    proof (`:=` onward) cut and whitespace collapsed. This string IS the content
    the library index addresses."""
    body = _decl_body(lean_text)
    match = re.search(r"\b(?:theorem|lemma)\b", body)
    if match is None:
        raise ValueError("goal .lean has no theorem/lemma declaration")
    decl = body[match.start():]
    cut = decl.find(":=")
    if cut == -1:
        raise ValueError("goal .lean theorem has no ':=' proof separator")
    return re.sub(r"\s+", " ", decl[:cut]).strip()


def open_lines(lean_text: str) -> list[str]:
    """Top-level `open …` commands of a goal file, in order. A goal may state
    its theorem under an `open` (e.g. `open Finset` + bare `range`); the
    ADR-011 binding obligation restates the goal's type verbatim, so it must
    elaborate in the goal's own namespace context — these commands travel with
    the type into the generated binding module."""
    return [ln.strip() for ln in lean_text.splitlines()
            if ln.lstrip().startswith("open ")]


def import_lines(lean_text: str) -> list[str]:
    """Top-level ``import …`` commands of a goal file, in order.

    The generated binding restates the goal type verbatim, so notation and
    aliases such as ``ℕ`` must elaborate under the goal statement's import
    context, even when the proof module itself uses only core names like
    ``Nat``.
    """
    return [ln.strip() for ln in lean_text.splitlines()
            if ln.lstrip().startswith("import ")]


def theorem_name(lean_text: str) -> str:
    """The declared name of `theorem <name> …` / `lemma <name> …`."""
    match = re.search(r"\b(?:theorem|lemma)\s+([A-Za-z_][A-Za-z0-9_']*)", lean_text)
    if match is None:
        raise ValueError("goal .lean has no named theorem/lemma")
    return match.group(1)


def statement_sha(lean_text: str) -> str:
    """Content address: sha256 (lowercase hex) of `statement`."""
    return hashlib.sha256(statement(lean_text).encode("utf-8")).hexdigest()


def foralltype(lean_text: str) -> str:
    """The goal theorem's TYPE as a closed ∀-expression (ADR-011 binding).
    `theorem <n> <binders> : <prop> := …` → `∀ <binders>, <prop>` (or `<prop>`
    with no binders). The binder/prop split is the first `:` at bracket depth 0
    — binder colons sit inside `()`/`{}`/`[]`."""
    body = _decl_body(lean_text)
    match = re.search(r"\b(?:theorem|lemma)\s+[A-Za-z_][A-Za-z0-9_']*", body)
    if match is None:
        raise ValueError("goal .lean has no named theorem/lemma")
    decl = body[match.end():]
    # Native goals may use := inside a binder, let or named argument. For
    # goal stubs the terminal proof marker identifies the whole signature.
    # Keep the historical statement_sha format used by registered skeletons.
    stub = re.search(r":=\s*(?:by\s+)?sorry\s*\Z", decl)
    cut = stub.start() if stub else decl.find(":=")
    if cut == -1:
        raise ValueError("goal .lean theorem has no ':=' proof separator")
    sig = decl[:cut]
    depth = 0
    split = -1
    for i, ch in enumerate(sig):
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == ":" and depth == 0:
            split = i
            break
    if split == -1:
        raise ValueError("goal theorem signature has no top-level ':'")
    # A let body can start on the next line without a semicolon. Collapsing
    # that newline would parse the body as arguments to the let value.
    binders = sig[:split].strip()
    prop = sig[split + 1:].strip()
    if ":=" not in sig:
        binders = re.sub(r"\s+", " ", binders)
        prop = re.sub(r"\s+", " ", prop)
    return f"∀ {binders}, {prop}" if binders else prop
