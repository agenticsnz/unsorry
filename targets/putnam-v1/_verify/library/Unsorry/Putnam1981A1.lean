import Mathlib

open Topology Filter Set Polynomial Function
noncomputable abbrev putnam_1981_a1_solution : ℝ := 1/8

theorem putnam_1981_a1 (P : ℕ → ℕ → Prop)
    (hP : ∀ n k, P n k ↔ 5^k ∣ ∏ m ∈ Finset.Icc 1 n, (m^m : ℤ))
    (E : ℕ → ℕ)
    (hE : ∀ n ∈ Ici 1, P n (E n) ∧ ∀ k : ℕ, P n k → k ≤ E n) :
    Tendsto (fun n : ℕ => ((E n) : ℝ)/n^2) atTop (𝓝 putnam_1981_a1_solution) := by
  have hp : Nat.Prime 5 := by decide
  let A (n : ℕ) := ∏ m ∈ Finset.Icc 1 n, m ^ m
  let V (n : ℕ) := (A n).factorization 5
  have hA (n : ℕ) : A n ≠ 0 := by
    refine Finset.prod_ne_zero_iff.mpr fun m hm => pow_ne_zero _ ?_
    have h := (Finset.mem_Icc.mp hm).1
    omega
  have eqV (n : ℕ) (hn : 0 < n) : E n = V n := by
    have spec (k : ℕ) : P n k ↔ k ≤ V n := by
      rw [hP, show V n = (A n).factorization 5 from rfl, ← hp.pow_dvd_iff_le_factorization (hA n)]
      unfold A
      exact_mod_cast Iff.rfl
    obtain ⟨he, hm⟩ := hE n hn
    exact le_antisymm ((spec _).mp he) (hm _ ((spec _).mpr le_rfl))
  have step (n : ℕ) : V (n + 1) = V n + (n + 1) * (n + 1).factorization 5 := by
    have h : A (n + 1) = A n * (n + 1) ^ (n + 1) :=
      Finset.prod_Icc_succ_top (by omega) (fun m : ℕ => m ^ m)
    unfold V
    rw [h, Nat.factorization_mul (hA n) (by positivity), Finsupp.add_apply,
      Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]
  -- Only multiples of five contribute, and each one carries a smaller valuation.
  have recur (n : ℕ) :
      2 * V n = 10 * V (n / 5) + 5 * (n / 5) * (n / 5 + 1) := by
    induction n with
    | zero => simp [V, A]
    | succ n ih =>
      rw [step]
      by_cases h : 5 ∣ n + 1
      · have he : n + 1 = 5 * (n / 5 + 1) := by omega
        have hf : (n + 1).factorization 5 = 1 + (n / 5 + 1).factorization 5 := by
          rw [he, Nat.factorization_mul (by decide) (by omega), Finsupp.add_apply,
            hp.factorization_self]
        rw [hf, show (n + 1) / 5 = n / 5 + 1 by omega, step, he]
        nlinarith
      · rw [Nat.factorization_eq_zero_of_not_dvd h, mul_zero, add_zero,
          show (n + 1) / 5 = n / 5 by omega]
        exact ih
  have err (n : ℕ) : |8 * (V n : ℝ) - n ^ 2| ≤ 16 * n * Real.sqrt n := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      rcases Nat.eq_zero_or_pos n with rfl | hn
      · simp [V, A]
      let m := n / 5
      have hm : m = n / 5 := rfl
      have low : 5 * (m : ℝ) ≤ n := by exact_mod_cast (show 5 * m ≤ n by omega)
      have high : (n : ℝ) ≤ 5 * m + 4 := by exact_mod_cast (show n ≤ 5 * m + 4 by omega)
      have hs : 2 * Real.sqrt m ≤ Real.sqrt n := by
        apply le_of_sq_le_sq _ (by positivity)
        rw [mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity)]
        linarith [(Nat.cast_nonneg (α := ℝ) m)]
      have one : 1 ≤ Real.sqrt n := by
        simpa using Real.sqrt_le_sqrt (show (1 : ℝ) ≤ n by exact_mod_cast hn)
      have scale : 5 * (16 * (m : ℝ) * Real.sqrt m) + 8 * n ≤
          16 * n * Real.sqrt n := by
        have h := mul_le_mul low hs (by positivity) (by positivity)
        nlinarith [mul_le_mul_of_nonneg_left one (Nat.cast_nonneg (α := ℝ) n)]
      have e : |25 * (m : ℝ) ^ 2 + 20 * m - n ^ 2| ≤ 8 * (n : ℝ) := by
        have h := mul_le_mul (show (n : ℝ) - 5 * m ≤ 4 by linarith)
          (show (n : ℝ) + 5 * m ≤ 2 * n by linarith) (by positivity) (by norm_num)
        rw [abs_le]
        constructor <;> nlinarith [pow_le_pow_left₀ (by positivity) low 2, Nat.cast_nonneg (α := ℝ) m]
      have hr : 2 * (V n : ℝ) = 10 * V m + 5 * (m : ℝ) * (m + 1) := by
        exact_mod_cast recur n
      have hi := ih m (by omega)
      rw [abs_le] at hi e ⊢
      constructor <;> linarith
  have ht : Tendsto (fun n : ℕ => 2 / Real.sqrt n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (Real.tendsto_sqrt_atTop.comp tendsto_natCast_atTop_atTop)
  refine Metric.tendsto_nhds.mpr fun ε he => ?_
  filter_upwards [eventually_gt_atTop 0, ht.eventually (gt_mem_nhds he)] with n hn hε
  rw [Real.dist_eq, eqV n hn]
  refine lt_of_le_of_lt ?_ hε
  have hn' : 0 < (n : ℝ) := by positivity
  have hs := Real.sqrt_pos.mpr hn'
  unfold putnam_1981_a1_solution
  rw [abs_le]
  have ⟨h₁, h₂⟩ := abs_le.mp (err n)
  rw [show 2 / Real.sqrt n = 2 * Real.sqrt n / (n : ℝ) by
    field_simp; nlinarith [Real.sq_sqrt hn'.le]]
  constructor <;> field_simp <;> linarith
