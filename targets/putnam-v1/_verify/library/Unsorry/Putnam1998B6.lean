import Mathlib

open Set Function Metric

theorem putnam_1998_b6 : ∀ a b c : ℤ, ∃ n : ℤ, n > 0 ∧ ¬(∃ k : ℤ, k = Real.sqrt (n^3 + a * n^2 + b * n + c)) := by
  intro a b c
  by_contra! h
  let P (x : ℤ) := x ^ 3 + a * x ^ 2 + b * x + c
  let n := |a| + |b| + |c| + 1
  have residue (x : ℤ) (hx : n ≤ x) : P x % 4 = 0 ∨ P x % 4 = 1 := by
    have h1 : 1 ≤ x := by
      unfold n at hx
      linarith [abs_nonneg a, abs_nonneg b, abs_nonneg c]
    have h2 : 0 ≤ P x := by
      have h3 : 0 ≤ x + a - |b| - |c| := by
        unfold n at hx
        linarith [neg_le_abs a]
      have h4 : x ≤ x ^ 2 := by nlinarith
      unfold P
      nlinarith [mul_nonneg h3 (sq_nonneg x),
        mul_le_mul_of_nonneg_left h4 (abs_nonneg b),
        mul_le_mul_of_nonneg_right (neg_le_abs b) (by omega : 0 ≤ x),
        mul_le_mul_of_nonneg_left (show 1 ≤ x ^ 2 by omega) (abs_nonneg c),
        neg_le_abs c]
    obtain ⟨k, hk⟩ := h x (by omega)
    have hs : (k : ℝ) ^ 2 = (P x : ℝ) := by
      rw [hk]
      have hh : 0 ≤ (P x : ℝ) := by exact_mod_cast h2
      unfold P at hh ⊢
      push_cast at hh ⊢
      exact Real.sq_sqrt hh
    have he : k ^ 2 = P x := by exact_mod_cast hs
    rw [← he, sq, Int.mul_emod]
    have hb : k % 4 < 4 := Int.emod_lt_of_pos k (by decide)
    have hl : 0 ≤ k % 4 := Int.emod_nonneg k (by decide)
    interval_cases k % 4 <;> decide
  -- Two square values of the same parity agree modulo four.
  have same (x : ℤ) (hx : n ≤ x) : P (x + 2) % 4 = P x % 4 := by
    have he : P (x + 2) - P x = 2 * (3 * x ^ 2 + 6 * x + 4 + 2 * a * x + 2 * a + b) := by
      unfold P
      ring
    have h0 := residue x hx
    have h2 := residue (x + 2) (by omega)
    omega
  have h0 := same n le_rfl
  have h1 := same (n + 1) (by omega)
  have hd : P (n + 1 + 2) - P (n + 1) - (P (n + 2) - P n) = 12 * n + 18 + 4 * a := by
    unfold P
    ring
  omega
