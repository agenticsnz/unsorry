import Mathlib

open Topology Filter Polynomial

theorem putnam_1963_b5 (a : ℤ → ℝ)
(haineq : ∀ n ≥ 1, ∀ k : ℤ, (n ≤ k ∧ k ≤ 2 * n) → (0 ≤ a k ∧ a k ≤ 100 * a n))
(haseries : ∃ S : ℝ, Tendsto (fun N : ℕ => ∑ n : Fin N, a n) atTop (𝓝 S))
: Tendsto (fun n : ℤ => n * a n) atTop (𝓝 0) := by
  obtain ⟨S, hS⟩ := haseries
  have hS' : Tendsto (fun N : ℕ => ∑ n ∈ Finset.range N, a (n : ℤ)) atTop (𝓝 S) := by
    convert hS using 1
    ext N
    exact (Fin.sum_univ_eq_sum_range (fun n : ℕ => a (n : ℤ)) N).symm
  rw [Metric.tendsto_atTop] at hS' ⊢
  intro ε hε
  obtain ⟨M0, hM0⟩ := hS' (ε / 400) (by positivity)
  refine ⟨max (2 * (M0 : ℤ) + 2) 4, fun k hk => ?_⟩
  have hk_ge4 : 4 ≤ k := le_trans (le_max_right _ _) hk
  have hk_geM : 2 * (M0 : ℤ) + 2 ≤ k := le_trans (le_max_left _ _) hk
  let K : ℕ := k.toNat
  have hK_eq : (K : ℤ) = k := Int.toNat_of_nonneg (by omega)
  have hK_ge4 : 4 ≤ K := by omega
  let m : ℕ := (K + 1) / 2
  have hm_geM0 : M0 ≤ m := by omega
  have hm_ge1 : 1 ≤ m := by omega
  have hm_le_K : m ≤ K := by omega
  have hK_le_2m : K ≤ 2 * m := by omega
  have ha_nn : 0 ≤ a k := (haineq k (by omega) k ⟨le_rfl, by omega⟩).1
  have hterm : ∀ j ∈ Finset.Icc m K, a k ≤ 100 * a (j : ℤ) := by
    intro j hj
    simp only [Finset.mem_Icc] at hj
    exact (haineq (j : ℤ) (by omega) k ⟨by omega, by omega⟩).2
  have hsum_le : ((Finset.Icc m K).card : ℝ) * a k ≤
      100 * ∑ j ∈ Finset.Icc m K, a (j : ℤ) := by
    have h1 : ∑ _j ∈ Finset.Icc m K, a k ≤ ∑ j ∈ Finset.Icc m K, 100 * a (j : ℤ) :=
      Finset.sum_le_sum hterm
    rw [Finset.sum_const, nsmul_eq_mul, ← Finset.mul_sum] at h1
    exact h1
  have hcard : (Finset.Icc m K).card = K + 1 - m := by
    rw [Nat.card_Icc]
  have hsplit : ∑ j ∈ Finset.Icc m K, a (j : ℤ) =
      (∑ j ∈ Finset.range (K + 1), a (j : ℤ)) - (∑ j ∈ Finset.range m, a (j : ℤ)) := by
    have hdisj : Disjoint (Finset.range m) (Finset.Icc m K) := by
      rw [Finset.disjoint_left]
      intro j hj1 hj2
      simp only [Finset.mem_range, Finset.mem_Icc] at hj1 hj2
      omega
    have hunion : Finset.range m ∪ Finset.Icc m K = Finset.range (K + 1) := by
      ext j
      simp only [Finset.mem_union, Finset.mem_range, Finset.mem_Icc]
      omega
    have hadd := Finset.sum_union hdisj (f := fun j : ℕ => a (j : ℤ))
    rw [hunion] at hadd
    linarith
  have htail1 : |(∑ j ∈ Finset.range (K + 1), a (j : ℤ)) - S| < ε / 400 := by
    simpa [Real.dist_eq] using hM0 (K + 1) (by omega)
  have htail2 : |(∑ j ∈ Finset.range m, a (j : ℤ)) - S| < ε / 400 := by
    simpa [Real.dist_eq] using hM0 m hm_geM0
  have htail : ∑ j ∈ Finset.Icc m K, a (j : ℤ) < ε / 200 := by
    rw [hsplit]
    rw [abs_lt] at htail1 htail2
    linarith
  have hK_le_2card : (K : ℝ) ≤ 2 * ((Finset.Icc m K).card : ℝ) := by
    rw [hcard]
    have hnat : K ≤ 2 * (K + 1 - m) := by omega
    exact_mod_cast hnat
  have hk_real : (k : ℝ) = (K : ℝ) := by exact_mod_cast hK_eq.symm
  rw [Real.dist_eq, sub_zero, hk_real, abs_of_nonneg (by positivity)]
  calc (K : ℝ) * a k
      ≤ (2 * ((Finset.Icc m K).card : ℝ)) * a k :=
        mul_le_mul_of_nonneg_right hK_le_2card ha_nn
    _ = 2 * (((Finset.Icc m K).card : ℝ) * a k) := by ring
    _ ≤ 2 * (100 * ∑ j ∈ Finset.Icc m K, a (j : ℤ)) := by linarith
    _ < 2 * (100 * (ε / 200)) := by linarith
    _ = ε := by ring
