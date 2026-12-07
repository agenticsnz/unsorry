import Mathlib

open EuclideanGeometry Topology Filter Complex

theorem putnam_1965_a3 (a : ℕ → ℝ) (α : ℂ) :
    Tendsto (fun n : ℕ => (∑ k ∈ Finset.Icc 1 n, exp (I * a k)) / n) atTop (𝓝 α) ↔
    Tendsto (fun n : ℕ => (∑ k ∈ Finset.Icc 1 (n ^ 2), exp (I * a k)) / n ^ 2) atTop (𝓝 α) := by
  constructor
  · intro h
    have hsq : Tendsto (fun n : ℕ => n ^ 2) atTop atTop :=
      tendsto_pow_atTop (by norm_num : 2 ≠ 0)
    simpa [Function.comp_def, Nat.cast_pow] using h.comp hsq
  · intro h
    rw [Metric.tendsto_atTop] at h ⊢
    intro ε hε
    obtain ⟨N₁, hN₁⟩ := h (ε / 2) (by linarith)
    obtain ⟨N₂, hN₂⟩ := exists_nat_gt (8 / ε)
    let K := max (max N₁ N₂) 1
    refine ⟨K ^ 2, fun n hn => ?_⟩
    let m : ℕ := Nat.sqrt n
    have hmK : K ≤ m := by
      have : K ≤ Nat.sqrt (K ^ 2) := by rw [sq, Nat.sqrt_eq]
      exact le_trans this (Nat.sqrt_le_sqrt hn)
    have hm1 : 1 ≤ m := le_trans (le_max_right _ _) hmK
    have hmN₁ : N₁ ≤ m := le_trans (le_trans (le_max_left _ _) (le_max_left _ _)) hmK
    have hmN₂ : N₂ ≤ m := le_trans (le_trans (le_max_right _ _) (le_max_left _ _)) hmK
    have hle : m ^ 2 ≤ n := by simpa [sq] using Nat.sqrt_le n
    have hlt : n < (m + 1) ^ 2 := by simpa [sq] using Nat.lt_succ_sqrt n
    have hdiff_nat : n - m ^ 2 ≤ 2 * m := Nat.sub_le_iff_le_add.mpr (by nlinarith)
    have hm_pos : (0 : ℝ) < m := by exact_mod_cast hm1
    have hn_pos : (0 : ℝ) < n := by
      have : 1 ≤ n := le_trans (by nlinarith : 1 ≤ m ^ 2) hle
      exact_mod_cast this
    let S : ℕ → ℂ := fun t => ∑ k ∈ Finset.Icc 1 t, exp (I * a k)
    have hnorm_unit : ∀ k : ℕ, ‖exp (I * (a k : ℂ))‖ = 1 := fun k => by
      rw [mul_comm, Complex.norm_exp_ofReal_mul_I]
    have hS_bound : ∀ t : ℕ, ‖S t‖ ≤ t := fun t => by
      calc ‖S t‖ ≤ ∑ k ∈ Finset.Icc 1 t, ‖exp (I * (a k : ℂ))‖ := norm_sum_le _ _
        _ = ∑ _k ∈ Finset.Icc 1 t, (1 : ℝ) := Finset.sum_congr rfl fun k _ => hnorm_unit k
        _ = (Finset.Icc 1 t).card := by simp
        _ = t := by simp [Nat.card_Icc]
    have hS_diff : ‖S n - S (m ^ 2)‖ ≤ (n - m ^ 2 : ℕ) := by
      have hsplit : Finset.Icc 1 n = Finset.Icc 1 (m ^ 2) ∪ Finset.Icc (m ^ 2 + 1) n := by
        ext k; simp only [Finset.mem_union, Finset.mem_Icc]; omega
      have hdisj : Disjoint (Finset.Icc 1 (m ^ 2)) (Finset.Icc (m ^ 2 + 1) n) := by
        rw [Finset.disjoint_left]; intro k h1 h2
        simp only [Finset.mem_Icc] at h1 h2; omega
      have hsub : S n - S (m ^ 2) = ∑ k ∈ Finset.Icc (m ^ 2 + 1) n, exp (I * a k) := by
        simp only [S, hsplit, Finset.sum_union hdisj, add_sub_cancel_left]
      rw [hsub]
      calc ‖∑ k ∈ Finset.Icc (m ^ 2 + 1) n, exp (I * a k)‖
          ≤ ∑ k ∈ Finset.Icc (m ^ 2 + 1) n, ‖exp (I * (a k : ℂ))‖ := norm_sum_le _ _
        _ = ∑ _k ∈ Finset.Icc (m ^ 2 + 1) n, (1 : ℝ) := Finset.sum_congr rfl fun k _ => hnorm_unit k
        _ = (Finset.Icc (m ^ 2 + 1) n).card := by simp
        _ = ((n - m ^ 2 : ℕ) : ℝ) := by simp [Nat.card_Icc]
    have hcast_diff : ((n - m ^ 2 : ℕ) : ℝ) = (n : ℝ) - (m : ℝ) ^ 2 := by
      rw [Nat.cast_sub hle, Nat.cast_pow]
    have hgap : dist (S n / (n : ℂ)) (S (m ^ 2) / ((m : ℂ) ^ 2)) < ε / 2 := by
      rw [dist_eq_norm]
      have hid : S n / (n : ℂ) - S (m ^ 2) / ((m : ℂ) ^ 2) =
          (S n - S (m ^ 2)) / (n : ℂ) - S (m ^ 2) * (((n : ℂ) - (m : ℂ) ^ 2) / ((n : ℂ) * (m : ℂ) ^ 2)) := by
        have hn_ne : (n : ℂ) ≠ 0 := by exact_mod_cast hn_pos.ne'
        have hm_ne : (m : ℂ) ≠ 0 := by exact_mod_cast hm_pos.ne'
        field_simp [hn_ne, hm_ne]; ring
      rw [hid]
      have h1 : ‖(S n - S (m ^ 2)) / (n : ℂ)‖ ≤ ((n : ℝ) - (m : ℝ) ^ 2) / n := by
        rw [norm_div, Complex.norm_natCast]
        exact div_le_div_of_nonneg_right (hcast_diff ▸ hS_diff) hn_pos.le
      have h2 : ‖S (m ^ 2) * (((n : ℂ) - (m : ℂ) ^ 2) / ((n : ℂ) * (m : ℂ) ^ 2))‖ ≤
          ((n : ℝ) - (m : ℝ) ^ 2) / n := by
        rw [norm_mul, norm_div, norm_mul, Complex.norm_natCast, norm_pow, Complex.norm_natCast]
        have hnum : ‖(n : ℂ) - (m : ℂ) ^ 2‖ = (n : ℝ) - (m : ℝ) ^ 2 := by
          have : (n : ℂ) - (m : ℂ) ^ 2 = (((n : ℝ) - (m : ℝ) ^ 2 : ℝ) : ℂ) := by push_cast; rfl
          rw [this, Complex.norm_real, Real.norm_of_nonneg]
          have : (m : ℝ) ^ 2 ≤ (n : ℝ) := by exact_mod_cast hle
          linarith
        rw [hnum]
        have hSm := hS_bound (m ^ 2)
        rw [Nat.cast_pow] at hSm
        calc ‖S (m ^ 2)‖ * (((n : ℝ) - (m : ℝ) ^ 2) / ((n : ℝ) * (m : ℝ) ^ 2))
            ≤ (m : ℝ) ^ 2 * (((n : ℝ) - (m : ℝ) ^ 2) / ((n : ℝ) * (m : ℝ) ^ 2)) := by
              refine mul_le_mul_of_nonneg_right hSm ?_
              have : (m : ℝ) ^ 2 ≤ (n : ℝ) := by exact_mod_cast hle
              exact div_nonneg (by linarith) (by positivity)
          _ = ((n : ℝ) - (m : ℝ) ^ 2) / n := by field_simp [hn_pos.ne', hm_pos.ne']
      have htri : ‖(S n - S (m ^ 2)) / (n : ℂ) -
          S (m ^ 2) * (((n : ℂ) - (m : ℂ) ^ 2) / ((n : ℂ) * (m : ℂ) ^ 2))‖ ≤
          2 * ((n : ℝ) - (m : ℝ) ^ 2) / n := by
        calc ‖(S n - S (m ^ 2)) / (n : ℂ) -
              S (m ^ 2) * (((n : ℂ) - (m : ℂ) ^ 2) / ((n : ℂ) * (m : ℂ) ^ 2))‖
            ≤ ‖(S n - S (m ^ 2)) / (n : ℂ)‖ +
              ‖S (m ^ 2) * (((n : ℂ) - (m : ℂ) ^ 2) / ((n : ℂ) * (m : ℂ) ^ 2))‖ := norm_sub_le _ _
          _ ≤ ((n : ℝ) - (m : ℝ) ^ 2) / n + ((n : ℝ) - (m : ℝ) ^ 2) / n := add_le_add h1 h2
          _ = 2 * ((n : ℝ) - (m : ℝ) ^ 2) / n := by ring
      have h4m : 2 * ((n : ℝ) - (m : ℝ) ^ 2) / n ≤ 4 / m := by
        have hd : (n : ℝ) - (m : ℝ) ^ 2 ≤ 2 * m := by
          rw [← hcast_diff]; exact_mod_cast hdiff_nat
        have hm2_le : (m : ℝ) ^ 2 ≤ n := by exact_mod_cast hle
        rw [div_le_div_iff₀ hn_pos hm_pos]
        nlinarith
      have hm_big : 8 / ε < m := lt_of_lt_of_le hN₂ (by exact_mod_cast hmN₂)
      have h4lt : 4 / (m : ℝ) < ε / 2 := by
        rw [div_lt_div_iff₀ hm_pos (by norm_num)]
        have := (div_lt_iff₀ hε).mp hm_big
        linarith
      linarith
    have hmain : dist (S (m ^ 2) / ((m : ℂ) ^ 2)) α < ε / 2 := hN₁ m hmN₁
    exact lt_of_le_of_lt (dist_triangle _ _ _) (by linarith)
