import Mathlib

open Matrix Filter Topology Set Nat

theorem putnam_1969_a6 (x : ℕ → ℝ)
(y : ℕ → ℝ)
(hy1 : ∀ n ≥ 2, y n = x (n-1) + 2 * (x n))
(hy2 : ∃ c : ℝ, Tendsto y atTop (𝓝 c))
: ∃ C : ℝ, Tendsto x atTop (𝓝 C) := by
  obtain ⟨c, hc⟩ := hy2
  refine ⟨c / 3, ?_⟩
  rw [Metric.tendsto_atTop] at hc ⊢
  intro ε hε
  obtain ⟨N0, hN0⟩ := hc (ε / 2) (by positivity)
  let N : ℕ := max N0 1
  have hN_ge : N ≥ 1 := le_max_right _ _
  have hbound : ∀ k : ℕ, |x (N + k) - c / 3| ≤ (1 / 2 : ℝ) ^ k * |x N - c / 3| + ε / 2 := by
    intro k
    induction k with
    | zero =>
      simp only [Nat.add_zero, pow_zero, one_mul]
      linarith
    | succ k ih =>
      have hge2 : N + (k + 1) ≥ 2 := by omega
      have hgeN0 : N + (k + 1) ≥ N0 := le_trans (le_max_left _ _) (Nat.le_add_right _ _)
      have hyk := hy1 (N + (k + 1)) hge2
      have hsub : N + (k + 1) - 1 = N + k := by omega
      rw [hsub] at hyk
      have hvy : |y (N + (k + 1)) - c| < ε / 2 := by
        simpa [Real.dist_eq] using hN0 (N + (k + 1)) hgeN0
      have hident : x (N + (k + 1)) - c / 3 =
          ((y (N + (k + 1)) - c) - (x (N + k) - c / 3)) / 2 := by linarith
      rw [hident, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      have htri : |(y (N + (k + 1)) - c) - (x (N + k) - c / 3)| ≤
          |y (N + (k + 1)) - c| + |x (N + k) - c / 3| := abs_sub _ _
      calc |(y (N + (k + 1)) - c) - (x (N + k) - c / 3)| / 2
          ≤ (|y (N + (k + 1)) - c| + |x (N + k) - c / 3|) / 2 := by linarith
        _ ≤ (ε / 2 + ((1 / 2 : ℝ) ^ k * |x N - c / 3| + ε / 2)) / 2 := by linarith
        _ = (1 / 2 : ℝ) ^ (k + 1) * |x N - c / 3| + ε / 2 := by rw [pow_succ]; ring
  have htend : Tendsto (fun k : ℕ => (1 / 2 : ℝ) ^ k * |x N - c / 3|) atTop (𝓝 0) := by
    have h0 : Tendsto (fun k : ℕ => (1 / 2 : ℝ) ^ k) atTop (𝓝 0) :=
      tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
    simpa using h0.mul_const |x N - c / 3|
  rw [Metric.tendsto_atTop] at htend
  obtain ⟨K, hK⟩ := htend (ε / 2) (by positivity)
  refine ⟨N + K, fun n hn => ?_⟩
  rw [Real.dist_eq]
  have hnk : N + (n - N) = n := by omega
  have hkK : n - N ≥ K := by omega
  have h1 := hbound (n - N)
  rw [hnk] at h1
  have h2 := hK (n - N) hkK
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)] at h2
  linarith
