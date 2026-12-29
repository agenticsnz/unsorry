import Mathlib

section

open MeasureTheory

private lemma unitIntegrable {g : unitInterval → ℝ} (h : Continuous g) :
    Integrable g volume :=
  h.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

private lemma meanContinuous (f : unitInterval → unitInterval → ℝ)
    (h : Continuous (Function.uncurry f)) :
    Continuous (fun x => ∫ y, f x y) := by
  simpa only [setIntegral_univ] using
    continuous_parametric_integral_of_continuous (μ := volume) (f := f) h isCompact_univ

private lemma meanSwap (f : unitInterval → unitInterval → ℝ)
    (h : Continuous (Function.uncurry f)) :
    (∫ x, ∫ y, f x y) = ∫ y, ∫ x, f x y :=
  integral_integral_swap (f := f)
    (h.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))

private lemma varianceIdentity {g : unitInterval → ℝ} (h : Continuous g) :
    (∫ x, (g x - ∫ t, g t) ^ 2) = (∫ x, g x ^ 2) - (∫ t, g t) ^ 2 := by
  let m := ∫ t, g t
  have he : (fun x => (g x - m) ^ 2) = fun x => g x ^ 2 - 2 * m * g x + m ^ 2 := by
    funext x
    ring
  have hs := unitIntegrable (h.pow 2)
  have hm := (unitIntegrable h).const_mul (2 * m)
  change (∫ x, (g x - m) ^ 2) = (∫ x, g x ^ 2) - m ^ 2
  have hsub : Integrable (fun x => g x ^ 2 - 2 * m * g x) volume := hs.sub hm
  rw [he, integral_add hsub (integrable_const (m ^ 2)), integral_sub hs hm,
    integral_const_mul, integral_const]
  simp only [probReal_univ, one_smul]
  unfold m
  ring

private lemma sqMeanBound {g : unitInterval → ℝ} (h : Continuous g) :
    (∫ t, g t) ^ 2 ≤ ∫ t, g t ^ 2 := by
  apply sub_nonneg.mp
  rw [← varianceIdentity h]
  exact integral_nonneg (fun _ => sq_nonneg _)

end

open Nat Topology Filter

theorem putnam_2004_a6 (f : (Set.Icc (0 : ℝ) 1 × Set.Icc (0 : ℝ) 1) → ℝ)
(fcont : Continuous f)
: (∫ y : Set.Icc (0 : ℝ) 1, (∫ x : Set.Icc (0 : ℝ) 1, f (x, y)) ^ 2) + (∫ x : Set.Icc (0 : ℝ) 1, (∫ y : Set.Icc (0 : ℝ) 1, f (x, y)) ^ 2) ≤ (∫ y : Set.Icc (0 : ℝ) 1, (∫ x : Set.Icc (0 : ℝ) 1, f (x, y))) ^ 2 + (∫ y : Set.Icc (0 : ℝ) 1, (∫ x : Set.Icc (0 : ℝ) 1, (f (x, y)) ^ 2)) := by
  let A (y : unitInterval) := ∫ x, f (x, y)
  let B (x : unitInterval) := ∫ y, f (x, y)
  let M := ∫ y, A y
  have ha : Continuous A :=
    meanContinuous (fun y x => f (x, y)) (fcont.comp continuous_swap)
  have hb : Continuous B := meanContinuous (fun x y => f (x, y)) fcont
  have hm : (∫ x, B x) = M := meanSwap (fun x y => f (x, y)) fcont
  let G (x y : unitInterval) := (f (x, y) - A y) ^ 2
  have hg : Continuous (Function.uncurry G) := (fcont.sub (ha.comp continuous_snd)).pow 2
  have hc : Continuous (fun y : unitInterval => ∫ x, f (x, y) ^ 2) :=
    meanContinuous (fun y x => f (x, y) ^ 2) ((fcont.comp continuous_swap).pow 2)
  have point (x : unitInterval) : (B x - M) ^ 2 ≤ ∫ y, G x y := by
    have hx : Continuous (fun y => f (x, y)) := fcont.comp (continuous_const.prodMk continuous_id)
    have h := sqMeanBound (hx.sub ha)
    rw [MeasureTheory.integral_sub (unitIntegrable hx) (unitIntegrable ha)] at h
    exact h
  have le : (∫ x, (B x - M) ^ 2) ≤ ∫ x, ∫ y, G x y :=
    MeasureTheory.integral_mono (unitIntegrable ((hb.sub continuous_const).pow 2))
      (unitIntegrable (meanContinuous G hg)) point
  have h₁ : (∫ x, (B x - M) ^ 2) = (∫ x, B x ^ 2) - M ^ 2 := by
    rw [← hm, varianceIdentity hb]
  have h₂ (y : unitInterval) : (∫ x, G x y) = (∫ x, f (x, y) ^ 2) - A y ^ 2 :=
    varianceIdentity (g := fun x => f (x, y))
      (fcont.comp (continuous_id.prodMk continuous_const))
  rw [h₁, meanSwap G hg] at le
  simp only [h₂] at le
  rw [MeasureTheory.integral_sub (unitIntegrable hc) (unitIntegrable (ha.pow 2))] at le
  change (∫ y, A y ^ 2) + (∫ x, B x ^ 2) ≤ M ^ 2 + ∫ y, ∫ x, f (x, y) ^ 2
  linarith
