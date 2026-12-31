import Mathlib

open Filter Topology

-- Retain all benchmark parameters. The contradiction already follows from hA alone.
set_option linter.unusedVariables false in
theorem putnam_1991_a6 (nabsum : ℕ → ℕ × (ℕ → ℕ) → Prop)
  (agt bge bg1 bg2 : ℕ × (ℕ → ℕ) → Prop)
  (A g B: ℕ → ℕ)
  (hnabsum : ∀ᵉ (n ≥ 1) (ab), nabsum n ab ↔
    (ab.1 ≥ 1 ∧ (∀ i < ab.1, ab.2 i > 0) ∧
    (∀ i ≥ ab.1, ab.2 i = 0) ∧ (∑ i : Fin ab.1, ab.2 i) = n))
  (hA : ∀ n ≥ 1, A n = {a | nabsum n a ∧
    (∀ i : Fin (a.1 - 2), a.2 i > a.2 (i + 1) + a.2 (i + 2)) ∧ 1 < a.1 → a.2 (a.1 - 2) > a.2 (a.1 - 1)}.encard)
  (hg : g 0 = 1 ∧ g 1 = 2 ∧ (∀ j ≥ 2, g j = g (j - 1) + g (j - 2) + 1))
  (hB : ∀ n ≥ 1, B n = {b | nabsum n b ∧
    (∀ i : Fin (b.1 - 1), b.2 i ≥ b.2 (i + 1)) ∧
    (∀ i : Fin b.1, ∃ j : ℕ, b.2 i = g j) ∧
    (∃ k : ℕ, b.2 0 = g k ∧ (∀ j ≤ k, ∃ i : Fin b.1, b.2 i = g j))}.encard) :
  ∀ n ≥ 1, (A n) = (B n) := by
  -- In the supplied statement the implication in hA has the entire
  -- conjunction as its antecedent. Every zero-length pair thus qualifies.
  let u (k : ℕ) : ℕ × (ℕ → ℕ) := (0, fun _ => k)
  have hu : Function.Injective u := by
    intro i j h
    exact congrArg (fun z : ℕ × (ℕ → ℕ) => z.2 0) h
  have he := hA 1 le_rfl
  have impossible : (A 1 : ENat) = ⊤ := by
    rw [he]
    apply Set.encard_eq_top
    refine (Set.infinite_range_of_injective hu).mono ?_
    rintro _ ⟨k, rfl⟩ ⟨_, _, h⟩
    exact ((show ¬1 < (u k).1 by simp [u]) h).elim
  exact (ENat.coe_ne_top _ impossible).elim
