import Mathlib

noncomputable abbrev putnam_1980_a3_solution : ℝ := Real.pi / 4

theorem putnam_1980_a3 : ∫ x in Set.Ioo 0 (Real.pi / 2), 1 / (1 + (Real.tan x) ^ (Real.sqrt 2)) = putnam_1980_a3_solution := by
  let f : ℝ → ℝ := fun x => 1 / (1 + (Real.tan x) ^ (Real.sqrt 2))
  change ∫ x in Set.Ioo 0 (Real.pi / 2), f x = Real.pi / 4
  have hsin_pos : ∀ x ∈ Set.Ioo (0 : ℝ) (Real.pi / 2), 0 < Real.sin x := fun x hx =>
    Real.sin_pos_of_pos_of_lt_pi hx.1 (by linarith [Real.pi_pos, hx.2])
  have hcos_pos : ∀ x ∈ Set.Ioo (0 : ℝ) (Real.pi / 2), 0 < Real.cos x := fun x hx =>
    Real.cos_pos_of_mem_Ioo ⟨by linarith [Real.pi_pos, hx.1], hx.2⟩
  have htan_pos : ∀ x ∈ Set.Ioo (0 : ℝ) (Real.pi / 2), 0 < Real.tan x := fun x hx => by
    rw [Real.tan_eq_sin_div_cos]
    exact div_pos (hsin_pos x hx) (hcos_pos x hx)
  have htan_cont : ContinuousOn Real.tan (Set.Ioo (0 : ℝ) (Real.pi / 2)) :=
    (Real.continuous_sin.continuousOn.div Real.continuous_cos.continuousOn
      (fun x hx => (hcos_pos x hx).ne')).congr (fun x _ => Real.tan_eq_sin_div_cos x)
  have hf_cont : ContinuousOn f (Set.Ioo (0 : ℝ) (Real.pi / 2)) := by
    refine continuousOn_const.div ?_ (fun x hx => ?_)
    · exact continuousOn_const.add
        (htan_cont.rpow_const (fun x hx => Or.inl (htan_pos x hx).ne'))
    · have hpow : 0 ≤ (Real.tan x) ^ (Real.sqrt 2) :=
        Real.rpow_nonneg (htan_pos x hx).le _
      linarith
  have hmap : Set.MapsTo (fun x : ℝ => Real.pi / 2 - x)
      (Set.Ioo (0 : ℝ) (Real.pi / 2)) (Set.Ioo (0 : ℝ) (Real.pi / 2)) := by
    intro x hx
    exact ⟨by linarith [hx.2], by linarith [hx.1]⟩
  have hg_cont : ContinuousOn (fun x => f (Real.pi / 2 - x)) (Set.Ioo (0 : ℝ) (Real.pi / 2)) :=
    hf_cont.comp (continuousOn_const.sub continuousOn_id) hmap
  have hf_bound : ∀ x ∈ Set.Ioo (0 : ℝ) (Real.pi / 2), ‖f x‖ ≤ 1 := by
    intro x hx
    have hpow : 0 ≤ (Real.tan x) ^ (Real.sqrt 2) :=
      Real.rpow_nonneg (htan_pos x hx).le _
    have hnonneg : 0 ≤ f x := by
      dsimp only [f]
      positivity
    rw [Real.norm_of_nonneg hnonneg]
    dsimp only [f]
    rw [div_le_one (by linarith)]
    linarith
  have hf_int : MeasureTheory.IntegrableOn f (Set.Ioo (0 : ℝ) (Real.pi / 2)) := by
    apply (MeasureTheory.integrable_const (1 : ℝ)).mono'
      (hf_cont.aestronglyMeasurable measurableSet_Ioo)
    filter_upwards [MeasureTheory.ae_restrict_mem (μ := MeasureTheory.volume) measurableSet_Ioo]
      with x hx
    exact hf_bound x hx
  have hg_int : MeasureTheory.IntegrableOn (fun x => f (Real.pi / 2 - x))
      (Set.Ioo (0 : ℝ) (Real.pi / 2)) := by
    apply (MeasureTheory.integrable_const (1 : ℝ)).mono'
      (hg_cont.aestronglyMeasurable measurableSet_Ioo)
    filter_upwards [MeasureTheory.ae_restrict_mem (μ := MeasureTheory.volume) measurableSet_Ioo]
      with x hx
    exact hf_bound (Real.pi / 2 - x) (hmap hx)
  have hsym : ∫ x in Set.Ioo (0 : ℝ) (Real.pi / 2), f (Real.pi / 2 - x) =
      ∫ x in Set.Ioo (0 : ℝ) (Real.pi / 2), f x := by
    have hreflect : (fun x : ℝ => Real.pi / 2 - x) ⁻¹' Set.Ioo (0 : ℝ) (Real.pi / 2) =
        Set.Ioo (0 : ℝ) (Real.pi / 2) := by
      ext x
      simp only [Set.mem_preimage, Set.mem_Ioo]
      constructor <;> intro h <;> constructor <;> linarith [h.1, h.2]
    have heq := (MeasureTheory.volume.measurePreserving_sub_left (Real.pi / 2)).setIntegral_preimage_emb
      (measurableEmbedding_subLeft _) f (Set.Ioo (0 : ℝ) (Real.pi / 2))
    rwa [hreflect] at heq
  have hsum : ∀ x ∈ Set.Ioo (0 : ℝ) (Real.pi / 2), f x + f (Real.pi / 2 - x) = 1 := by
    intro x hx
    have ht : 0 < Real.tan x := htan_pos x hx
    have htan_sub : Real.tan (Real.pi / 2 - x) = (Real.tan x)⁻¹ := by
      rw [Real.tan_eq_sin_div_cos, Real.tan_eq_sin_div_cos,
        Real.sin_pi_div_two_sub, Real.cos_pi_div_two_sub, inv_div]
    have hrpow : (Real.tan (Real.pi / 2 - x)) ^ (Real.sqrt 2) =
        ((Real.tan x) ^ (Real.sqrt 2))⁻¹ := by
      rw [htan_sub, Real.inv_rpow ht.le]
    have hp : 0 < (Real.tan x) ^ (Real.sqrt 2) := Real.rpow_pos_of_pos ht _
    dsimp only [f]
    rw [hrpow]
    have h1 : 1 / (1 + ((Real.tan x) ^ (Real.sqrt 2))⁻¹) =
        (Real.tan x) ^ (Real.sqrt 2) / (1 + (Real.tan x) ^ (Real.sqrt 2)) := by
      rw [div_eq_div_iff (by positivity) (by linarith)]
      rw [one_mul, mul_add, mul_one, mul_inv_cancel₀ hp.ne', add_comm]
    rw [h1, ← add_div, div_self (by linarith)]
  have htotal : (∫ x in Set.Ioo (0 : ℝ) (Real.pi / 2), f x) +
      (∫ x in Set.Ioo (0 : ℝ) (Real.pi / 2), f (Real.pi / 2 - x)) = Real.pi / 2 := by
    rw [← MeasureTheory.integral_add hf_int hg_int]
    rw [MeasureTheory.setIntegral_congr_fun measurableSet_Ioo hsum]
    rw [← MeasureTheory.integral_Ioc_eq_integral_Ioo,
      ← intervalIntegral.integral_of_le (by positivity : (0 : ℝ) ≤ Real.pi / 2),
      intervalIntegral.integral_const, smul_eq_mul, mul_one, sub_zero]
  linarith
