import Mathlib

open Matrix Filter Topology Set Nat

theorem putnam_1969_b3 (T : ℕ → ℝ)
    (hT1 : ∀ n : ℕ, n ≥ 1 → (T n) * (T (n + 1)) = n)
    (hT2 : Tendsto (fun n => (T n) / (T (n + 1))) atTop (𝓝 1)) :
    Real.pi * (T 1) ^ 2 = 2 := by
  have hT_ne : ∀ n : ℕ, n ≥ 1 → T n ≠ 0 := by
    intro n hn h0
    have := hT1 n hn
    rw [h0, zero_mul] at this
    have : (0 : ℝ) < n := by exact_mod_cast hn
    linarith
  have hratio : ∀ k : ℕ,
      T (2 * k + 1) / T (2 * k + 2) =
        (T 1) ^ 2 * ∏ i ∈ Finset.range k,
          (((2 * (i : ℝ) + 2) / (2 * (i : ℝ) + 1)) * ((2 * (i : ℝ) + 2) / (2 * (i : ℝ) + 3))) := by
    intro k
    induction k with
    | zero =>
      simp only [mul_zero, zero_add, Finset.range_zero, Finset.prod_empty, mul_one]
      have h12 := hT1 1 (by norm_num)
      have hT2_ne := hT_ne 2 (by norm_num)
      rw [Nat.cast_one] at h12
      field_simp [hT2_ne]
      linarith [show T 1 = T 1 * (T 1 * T 2) by rw [h12, mul_one]]
    | succ k ih =>
      rw [Finset.prod_range_succ, ← mul_assoc, ← ih]
      have ha : T (2 * k + 1) * T (2 * k + 2) = ((2 * k + 1 : ℕ) : ℝ) := hT1 (2 * k + 1) (by omega)
      have hb : T (2 * k + 2) * T (2 * k + 3) = ((2 * k + 2 : ℕ) : ℝ) := hT1 (2 * k + 2) (by omega)
      have hc : T (2 * k + 3) * T (2 * k + 4) = ((2 * k + 3 : ℕ) : ℝ) := hT1 (2 * k + 3) (by omega)
      have hne1 := hT_ne (2 * k + 1) (by omega)
      have hne2 := hT_ne (2 * k + 2) (by omega)
      have hne3 := hT_ne (2 * k + 3) (by omega)
      have hne4 := hT_ne (2 * k + 4) (by omega)
      have hd1 : (2 * (k : ℝ) + 1) ≠ 0 := by positivity
      have hd3 : (2 * (k : ℝ) + 3) ≠ 0 := by positivity
      have heq3 : T (2 * k + 3) = (2 * (k : ℝ) + 2) / T (2 * k + 2) := by
        rw [eq_div_iff hne2]; push_cast at hb; linarith
      have heq4 : T (2 * k + 4) = (2 * (k : ℝ) + 3) / T (2 * k + 3) := by
        rw [eq_div_iff hne3]; push_cast at hc; linarith
      have heq1 : T (2 * k + 1) = (2 * (k : ℝ) + 1) / T (2 * k + 2) := by
        rw [eq_div_iff hne2]; push_cast at ha; exact ha
      have hidx1 : 2 * (k + 1) + 1 = 2 * k + 3 := by omega
      have hidx2 : 2 * (k + 1) + 2 = 2 * k + 4 := by omega
      rw [hidx1, hidx2, heq4, heq3, heq1]
      field_simp [hne2, hd1, hd3]
  have hsub : Tendsto (fun k : ℕ => T (2 * k + 1) / T (2 * k + 2)) atTop (𝓝 1) := by
    have hmono : Tendsto (fun k : ℕ => 2 * k + 1) atTop atTop := by
      rw [tendsto_atTop_atTop]
      exact fun b => ⟨b, fun k hk => by omega⟩
    have := hT2.comp hmono
    simpa [Function.comp_def, show ∀ k, 2 * k + 1 + 1 = 2 * k + 2 by omega] using this
  have hwallis : Tendsto (fun k : ℕ =>
      ∏ i ∈ Finset.range k,
        (((2 * (i : ℝ) + 2) / (2 * (i : ℝ) + 1)) * ((2 * (i : ℝ) + 2) / (2 * (i : ℝ) + 3))))
      atTop (𝓝 (Real.pi / 2)) := by
    exact Real.tendsto_prod_pi_div_two
  have hlim2 : Tendsto (fun k : ℕ => T (2 * k + 1) / T (2 * k + 2)) atTop
      (𝓝 ((T 1) ^ 2 * (Real.pi / 2))) := by
    have := hwallis.const_mul ((T 1) ^ 2)
    simpa [← hratio] using this
  have heq : (1 : ℝ) = (T 1) ^ 2 * (Real.pi / 2) := tendsto_nhds_unique hsub hlim2
  linarith
