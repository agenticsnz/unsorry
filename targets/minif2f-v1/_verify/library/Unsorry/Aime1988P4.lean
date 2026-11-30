import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem aime_1988_p4 (n : ℕ) (a : ℕ → ℝ) (h₀ : ∀ n, abs (a n) < 1)
  (h₁ : (∑ k ∈ Finset.range n, abs (a k)) = 19 + abs (∑ k ∈ Finset.range n, a k)) : 20 ≤ n := by
  have habsg : 0 ≤ abs (∑ k ∈ Finset.range n, a k) := abs_nonneg _
  -- Сумма модулей ≥ 19
  have hge : 19 ≤ ∑ k ∈ Finset.range n, abs (a k) := by linarith
  -- n > 0, значит range n непусто
  have hn0 : 0 < n := by
    by_contra h
    push_neg at h
    have h0 : n = 0 := by omega
    subst h0
    simp only [Finset.range_zero, Finset.sum_empty] at hge; norm_num at hge
  have hne : (Finset.range n).Nonempty := ⟨n - 1, Finset.mem_range.mpr (by omega)⟩
  -- Каждый член < 1, поэтому сумма модулей < n
  have hlt : ∑ k ∈ Finset.range n, abs (a k) < ∑ k ∈ Finset.range n, (1 : ℝ) :=
    Finset.sum_lt_sum_of_nonempty hne (fun k _ => h₀ k)
  simp only [Finset.sum_const, Finset.card_range] at hlt
  have hcast : (n : ℝ) = n • (1 : ℝ) := by simp
  -- 19 ≤ Σ|a| < n → n ≥ 20
  have hn20 : (19 : ℝ) < (n : ℝ) := by linarith
  have hnat : (19 : ℕ) < n := by exact_mod_cast hn20
  exact Nat.succ_le_of_lt hnat
