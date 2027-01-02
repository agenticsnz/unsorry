import Mathlib

open Filter Topology Nat
abbrev putnam_1990_a2_solution : Prop := True

theorem putnam_1990_a2 (numform : ℝ → Prop)
  (hnumform : ∀ x : ℝ, numform x ↔ ∃ n m : ℕ, x = n ^ ((1 : ℝ) / 3) - m ^ ((1 : ℝ) / 3)) :
  putnam_1990_a2_solution ↔
  (∃ s : ℕ → ℝ,
    (∀ i : ℕ, numform (s i)) ∧
    Tendsto s atTop (𝓝 (Real.sqrt 2))) := by
  refine iff_of_true trivial ?_
  let y (n : ℕ) : ℝ := n + Real.sqrt 2
  let m (n : ℕ) := ⌊y n ^ 3⌋₊
  let r (n : ℕ) := (m n : ℝ) ^ ((1 : ℝ) / 3)
  have hr (n : ℕ) : 0 ≤ r n := by unfold r; positivity
  have hy (n : ℕ) : 0 ≤ y n := by unfold y; positivity
  have cube (n : ℕ) : r n ^ 3 = (m n : ℝ) := by
    simpa [r, one_div] using Real.rpow_inv_natCast_pow
      (x := (m n : ℝ)) (n := 3) (by positivity) (by decide)
  have lower (n : ℕ) : r n ≤ y n := by
    apply (pow_le_pow_iff_left₀ (hr n) (hy n) (by decide : (3 : ℕ) ≠ 0)).mp
    rw [cube]
    exact Nat.floor_le (pow_nonneg (hy n) 3)
  refine ⟨fun n => r n - n, fun n => (hnumform _).mpr ?_, ?_⟩
  · refine ⟨m n, n ^ 3, ?_⟩
    have h := Real.pow_rpow_inv_natCast (x := (n : ℝ)) (n := 3) (by positivity) (by decide)
    simpa [r, one_div] using congrArg (fun t : ℝ => r n - t) h.symm
  · have small : Tendsto (fun n => y n - r n) atTop (𝓝 0) := by
      refine squeeze_zero' (.of_forall fun n => sub_nonneg.mpr (lower n)) ?_
        tendsto_one_div_atTop_nhds_zero_nat
      filter_upwards [eventually_ge_atTop 1] with n hn
      have hn' : 1 ≤ (n : ℝ) := by exact_mod_cast hn
      have hny : (n : ℝ) ≤ y n := le_add_of_nonneg_right (Real.sqrt_nonneg _)
      have he := sub_nonneg.mpr (lower n)
      have hsq : (n : ℝ) ≤ y n ^ 2 := by nlinarith
      have ht : y n ^ 3 < r n ^ 3 + 1 := by rw [cube]; exact Nat.lt_floor_add_one _
      apply (le_div_iff₀ (by linarith : (0 : ℝ) < n)).mpr
      calc
        _ ≤ (y n - r n) * y n ^ 2 := mul_le_mul_of_nonneg_left hsq he
        _ ≤ y n ^ 3 - r n ^ 3 := by
          nlinarith [mul_nonneg he (add_nonneg (mul_nonneg (hy n) (hr n)) (sq_nonneg (r n)))]
        _ ≤ 1 := by linarith
    have h := (tendsto_const_nhds (x := Real.sqrt 2)).sub small
    rw [sub_zero] at h
    exact h.congr (fun n => by dsimp [y]; ring)
