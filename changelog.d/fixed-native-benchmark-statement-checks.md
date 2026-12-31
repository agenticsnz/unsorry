Gate A now generates statement bindings for proofs whose original goals live in
`benchmark-goals/` (ADR-110) and applies the create-only check to that directory.
Gate B checks suite index hashes against the same top-level statements. The checks
report missing or ambiguous suite statements and preserve the existing registry hashes.
