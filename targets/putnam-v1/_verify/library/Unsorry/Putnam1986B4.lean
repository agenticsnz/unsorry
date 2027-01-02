import Mathlib

open  Real Equiv Polynomial Filter Topology
abbrev putnam_1986_b4_solution : Prop := True

theorem putnam_1986_b4 (G : ℝ → ℝ)
(hGeq : ∀ r : ℝ, ∃ m n : ℤ, G r = |r - sqrt (m ^ 2 + 2 * n ^ 2)|)
(hGlb : ∀ r : ℝ, ∀ m n : ℤ, G r ≤ |r - sqrt (m ^ 2 + 2 * n ^ 2)|)
: (Tendsto G atTop (𝓝 0) ↔ putnam_1986_b4_solution) := by
  refine iff_of_true ?_ trivial
  have nonneg (r : ℝ) : 0 ≤ G r := by
    obtain ⟨m,n,h⟩ := hGeq r
    rw [h]
    exact abs_nonneg _
  have near (r : ℝ) (hr : 1 ≤ r) : G r ≤ 4 / √r := by
    have rp : 0 < r := by linarith
    -- First take the integer part, then approximate the residual square.
    let m := ⌊r⌋
    have m₀ : (0:ℝ) ≤ m := by exact_mod_cast Int.floor_nonneg.mpr rp.le
    have m₁ : (m:ℝ) ≤ r := Int.floor_le _
    have m₂ : r < (m:ℝ)+1 := Int.lt_floor_add_one _
    let t := √((r^2-(m:ℝ)^2)/2)
    have t₀ : 0 ≤ t := Real.sqrt_nonneg _
    have t₂ : t^2 = (r^2-(m:ℝ)^2)/2 := Real.sq_sqrt (by nlinarith)
    have tmax : t ≤ √r := by
      apply le_of_sq_le_sq _ (Real.sqrt_nonneg _)
      rw [Real.sq_sqrt rp.le]
      nlinarith [mul_nonneg (show 0 ≤ (m:ℝ)+1-r by linarith) (add_nonneg rp.le m₀)]
    let n := ⌊t⌋
    have n₀ : (0:ℝ) ≤ n := by exact_mod_cast Int.floor_nonneg.mpr t₀
    have n₁ : (n:ℝ) ≤ t := Int.floor_le _
    have n₂ : t < (n:ℝ)+1 := Int.lt_floor_add_one _
    let y := √((m:ℝ)^2+2*(n:ℝ)^2)
    have y₀ : 0 ≤ y := Real.sqrt_nonneg _
    have y₂ : y^2 = (m:ℝ)^2+2*(n:ℝ)^2 := Real.sq_sqrt (by positivity)
    have yr : y ≤ r := le_of_sq_le_sq (by nlinarith) rp.le
    have gap : r^2-y^2 ≤ 4*√r := by
      have h := mul_nonneg (show 0 ≤ (n:ℝ)+1-t by linarith) (add_nonneg t₀ n₀)
      nlinarith
    refine (hGlb r m n).trans ?_
    change |r-y| ≤ _
    rw [abs_of_nonneg (sub_nonneg.mpr yr), le_div_iff₀ (Real.sqrt_pos.2 rp)]
    apply le_of_mul_le_mul_right _ (Real.sqrt_pos.2 rp)
    rw [mul_assoc, ← sq, Real.sq_sqrt rp.le]
    nlinarith [mul_nonneg y₀ (sub_nonneg.mpr yr)]
  exact squeeze_zero' (Eventually.of_forall nonneg)
    ((eventually_ge_atTop (1:ℝ)).mono near) (tendsto_const_nhds.div_atTop Real.tendsto_sqrt_atTop)
