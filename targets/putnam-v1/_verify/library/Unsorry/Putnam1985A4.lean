import Mathlib

open Set Filter Topology Real
abbrev putnam_1985_a4_solution : Set (Fin 100) := {87}

theorem putnam_1985_a4 (a : ℕ → ℕ)
    (ha1 : a 1 = 3)
    (ha : ∀ i ≥ 1, a (i + 1) = 3 ^ a i) :
    {k : Fin 100 | ∀ N : ℕ, ∃ i ≥ N, a i % 100 = k} = putnam_1985_a4_solution := by
  have cycle (m : ℕ) (hm : m % 20 = 7) : 3 ^ m % 100 = 87 := by
    have h : m = 7 + 20 * (m / 20) := by
      have he := Nat.mod_add_div m 20
      rwa [hm, eq_comm] at he
    have p : 3 ^ 20 ≡ 1 [MOD 100] := by decide
    have q := (p.pow (m / 20)).mul_left (3 ^ 7)
    rw [one_pow, mul_one] at q
    rw [h, pow_add, pow_mul]
    exact q.trans (by decide : 3 ^ 7 ≡ 87 [MOD 100])
  have stable : ∀ i ≥ 3, a i % 100 = 87 := by
    intro i hi
    induction i, hi using Nat.le_induction with
    | base =>
      rw [ha 2 (by decide), ha 1 (by decide), ha1]
      exact cycle _ (by decide)
    | succ i hi ih =>
      rw [ha i (by omega)]
      apply cycle
      rw [← Nat.mod_mod_of_dvd (a i) (by decide : 20 ∣ 100), ih]
  ext k
  change (∀ N : ℕ, ∃ i ≥ N, a i % 100 = k.val) ↔ k = 87
  constructor
  · intro hk
    obtain ⟨i, hi, he⟩ := hk 3
    exact Fin.ext (he.symm.trans (stable i hi))
  · rintro rfl N
    exact ⟨max N 3, le_max_left _ _, stable _ (le_max_right _ _)⟩
