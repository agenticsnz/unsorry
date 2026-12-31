import Mathlib

open EuclideanGeometry Filter Topology Set MeasureTheory Metric

theorem putnam_1972_b3 (G : Type*) [Group G]
(A B : G)
(hab : A * B * A = B * A^2 * B ∧ A^3 = 1 ∧ (∃ n : ℤ, n > 0 ∧ B^(2*n - 1) = 1))
: B = 1 := by
  obtain ⟨h, ha, n, _, hn⟩ := hab
  have ha₂ : A ^ 2 = A⁻¹ := eq_inv_of_mul_eq_one_left (by rw [← pow_succ]; exact ha)
  let f := MulAut.conj A
  let Y := f B
  let Z := f Y
  have hz : Z = A⁻¹ * B * A := by
    change (f * f) B = _
    rw [← pow_two]
    dsimp only [f]
    rw [← map_pow, ha₂, MulAut.conj_apply, inv_inv]
  have hf : f Z = B := by
    rw [hz]
    simp [f, mul_assoc]
  have hY : Y = B * Z := by
    rw [hz]
    change A * B * A⁻¹ = _
    rw [← ha₂, show A * B * A ^ 2 = A * B * A * A by rw [pow_two, mul_assoc (A * B)], h]
    simp only [mul_assoc]
  have hZ : Z = Y * B := by
    have ht := congrArg f hY
    rw [map_mul, hf] at ht
    exact ht
  have hB : B = Z * Y := by
    have ht := congrArg f hZ
    rw [map_mul, hf] at ht
    exact ht
  have h₁ : B * Y * B = Y := by rw [mul_assoc, ← hZ, ← hY]
  have h₂ : Y * B * Y = B := by rw [← hZ, ← hB]
  have hs : B ^ 2 = Y ^ 2 := by
    calc
      B ^ 2 = B * (Y * B * Y) := by rw [h₂, pow_two]
      _ = B * Y * B * Y := by simp only [mul_assoc]
      _ = Y ^ 2 := by rw [h₁, pow_two]
  have hp : (B ^ 2) ^ n = B := by
    calc
      _ = B ^ ((2 : ℤ) * n) := by rw [zpow_mul, zpow_ofNat]
      _ = B ^ (2 * n - 1) * B := by rw [← zpow_add_one, sub_add_cancel]
      _ = B := by rw [hn, one_mul]
  have hc : Commute (B ^ 2) Y := by rw [hs]; exact (Commute.refl _).pow_left _
  have hby := (hc.zpow_left n).eq
  rw [hp] at hby
  have hone : B ^ 2 = 1 := by
    apply mul_left_cancel (a := Y)
    rw [pow_two, ← mul_assoc, ← hby, h₁, mul_one]
  rw [← hp, hone, one_zpow]
