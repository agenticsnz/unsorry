import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-- The positive witnesses correspond to the powers with exponent conjugate to `m`. -/
theorem putnam_1965_a6 (u v m : ℝ)
    (hu : 0 < u) (hv : 0 < v) (hm : 1 < m) :
    (∃ᵉ (x > 0) (y > 0),
      u * x + v * y = 1 ∧
      x ^ m + y ^ m = 1 ∧
      u = x ^ (m - 1) ∧
      v = y ^ (m - 1)) ↔
    ∃ n, u ^ n + v ^ n = 1 ∧ m⁻¹ + n⁻¹ = 1 := by
  have hm0 : m ≠ 0 := ne_of_gt (by linarith)
  have hm1 : m - 1 ≠ 0 := ne_of_gt (sub_pos.mpr hm)
  have hrecip : m⁻¹ + (m / (m - 1))⁻¹ = 1 := by
    rw [inv_div]
    field_simp
    ring
  constructor
  · rintro ⟨x, hx, y, hy, _, hpow, rfl, rfl⟩
    refine ⟨m / (m - 1), ?_, hrecip⟩
    have hcancel : (m - 1) * (m / (m - 1)) = m := by
      field_simp
    simpa only [← Real.rpow_mul hx.le, ← Real.rpow_mul hy.le, hcancel] using hpow
  · rintro ⟨n, hsum, hn⟩
    have hi : n⁻¹ = (m / (m - 1))⁻¹ := by linarith
    have he : m / (m - 1) = n := by simpa using (congrArg Inv.inv hi).symm
    let x := u ^ (m - 1)⁻¹
    let y := v ^ (m - 1)⁻¹
    have hx : 0 < x := Real.rpow_pos_of_pos hu _
    have hy : 0 < y := Real.rpow_pos_of_pos hv _
    have root_eq (z : ℝ) (hz : 0 < z) : (z ^ (m - 1)⁻¹) ^ (m - 1) = z := by
      rw [← Real.rpow_mul hz.le, inv_mul_cancel₀ hm1, Real.rpow_one]
    have power_eq (z : ℝ) (hz : 0 < z) : (z ^ (m - 1)⁻¹) ^ m = z ^ n := by
      rw [← Real.rpow_mul hz.le, mul_comm, ← div_eq_mul_inv, he]
    have hw : x ^ m + y ^ m = 1 := by
      simpa only [x, y, power_eq u hu, power_eq v hv] using hsum
    have hux : x ^ (m - 1) = u := root_eq u hu
    have hvy : y ^ (m - 1) = v := root_eq v hv
    refine ⟨x, hx, y, hy, ?_, hw, hux.symm, hvy.symm⟩
    rw [← hux, ← hvy, ← Real.rpow_add_one hx.ne', ← Real.rpow_add_one hy.ne', sub_add_cancel]
    exact hw
