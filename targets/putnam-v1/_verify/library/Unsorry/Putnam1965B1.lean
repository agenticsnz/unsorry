import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

open MeasureTheory Topology Filter

noncomputable abbrev putnam_1965_b1_solution : ℝ := 1 / 2

theorem putnam_1965_b1 :
    Tendsto (fun n : ℕ ↦ ∫ x in {x : Fin (n + 1) → ℝ | ∀ k, x k ∈ Set.Icc 0 1},
      (Real.cos (Real.pi / (2 * (n + 1)) * ∑ k : Fin (n + 1), x k)) ^ 2)
      atTop (𝓝 putnam_1965_b1_solution) := by
  apply Tendsto.congr' _ tendsto_const_nhds
  filter_upwards with n
  let X := Fin (n + 1) → ℝ
  let C : Set X := Set.Icc 0 1
  let a : ℝ := Real.pi / (2 * (n + 1))
  let f (x : X) := Real.cos (a * ∑ i, x i) ^ 2
  have hC : {x : X | ∀ k, x k ∈ Set.Icc 0 1} = C := by
    ext x
    exact ⟨fun h => ⟨fun i => (h i).1, fun i => (h i).2⟩,
      fun h i => ⟨h.1 i, h.2 i⟩⟩
  change (1 / 2 : ℝ) = ∫ x in {x : X | ∀ k, x k ∈ Set.Icc 0 1}, f x
  rw [hC]
  have hreflect : (fun x : X => 1 - x) ⁻¹' C = C := by
    ext x
    change ((0 : X) ≤ 1 - x ∧ 1 - x ≤ 1) ↔ (0 ≤ x ∧ x ≤ 1)
    simp [and_comm]
  -- Reflection in the center of the cube preserves the integral.
  have heq := (volume.measurePreserving_sub_left (1 : X)).setIntegral_preimage_emb
    (measurableEmbedding_subLeft _) f C
  rw [hreflect] at heq
  -- At reflected points the two angles are complementary.
  have hsum (x : X) : f (1 - x) + f x = 1 := by
    have hangle : a * (∑ i, (1 - x : X) i) = Real.pi / 2 - a * ∑ i, x i := by
      change a * (∑ i : Fin (n + 1), (1 - x i)) = _
      rw [Finset.sum_sub_distrib]
      simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
        mul_one, Nat.cast_add, Nat.cast_one]
      dsimp [a]
      field_simp [show (n : ℝ) + 1 ≠ 0 by positivity]
    simp only [f, hangle, Real.cos_pi_div_two_sub, Real.sin_sq_add_cos_sq]
  have hc : Continuous f := by dsimp [f]; fun_prop
  have hi : IntegrableOn f C := hc.continuousOn.integrableOn_compact isCompact_Icc
  have hir : IntegrableOn (fun x : X => f (1 - x)) C :=
    (hc.comp (continuous_const.sub continuous_id)).continuousOn.integrableOn_compact isCompact_Icc
  have hvol : volume.real C = 1 := by
    change (volume (Set.Icc (0 : Fin (n + 1) → ℝ) 1)).toReal = 1
    rw [Real.volume_Icc_pi_toReal zero_le_one]
    simp
  have htotal : (∫ x in C, f (1 - x)) + (∫ x in C, f x) = 1 := by
    rw [← integral_add hir hi]
    simp_rw [hsum]
    simp [hvol]
  linarith
