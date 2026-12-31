import Mathlib

section

open Set MeasureTheory
open scoped Pointwise

private abbrev Plane98 := EuclideanSpace ℝ (Fin 2)
private def verts98 : Set (Fin 2 → ℝ) := {![1, 0], 0, ![0, 1]}
private noncomputable def K98 := volume (convexHull ℝ verts98)

private lemma area98 (A B C : Plane98) :
    volume (convexHull ℝ {A, B, C}) = ENNReal.ofReal
      |(A 0 - B 0) * (C 1 - B 1) - (C 0 - B 0) * (A 1 - B 1)| * K98 := by
  let a := WithLp.ofLp A
  let b := WithLp.ofLp B
  let c := WithLp.ofLp C
  let M : Matrix (Fin 2) (Fin 2) ℝ :=
    !![a 0 - b 0, c 0 - b 0; a 1 - b 1, c 1 - b 1]
  have he : WithLp.toLp 2 ⁻¹' convexHull ℝ {A, B, C} = convexHull ℝ {a, b, c} := by
    let l : Plane98 →ₗ[ℝ] (Fin 2 → ℝ) := (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 2 => ℝ)).toLinearMap
    have e : WithLp.toLp 2 ⁻¹' convexHull ℝ {A, B, C} = l '' convexHull ℝ {A, B, C} := by
      ext x
      refine ⟨fun hx => ⟨WithLp.toLp 2 x, hx, rfl⟩, ?_⟩
      rintro ⟨y, hy, rfl⟩
      exact hy
    rw [e, l.image_convexHull, image_insert_eq, image_insert_eq, image_singleton]
    rfl
  have hmap : Matrix.toLin' M '' verts98 = {a - b, 0, c - b} := by
    have h1 : Matrix.toLin' M ![1, 0] = a - b := by
      ext i
      fin_cases i <;> simp [Matrix.toLin'_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_two, M]
    have h2 : Matrix.toLin' M ![0, 1] = c - b := by
      ext i
      fin_cases i <;> simp [Matrix.toLin'_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_two, M]
    rw [verts98, image_insert_eq, image_insert_eq, image_singleton, h1, map_zero, h2]
  have hs : b +ᵥ (Matrix.toLin' M '' verts98) = ({a, b, c} : Set (Fin 2 → ℝ)) := by
    rw [hmap]
    change (fun v => b + v) '' _ = _
    rw [image_insert_eq, image_insert_eq, image_singleton]
    simp
  have hf : ({A, B, C} : Set Plane98).Finite := by simp
  rw [← (PiLp.volume_preserving_toLp (Fin 2)).measure_preimage
      hf.isCompact_convexHull.measurableSet.nullMeasurableSet, he, ← hs, convexHull_vadd, measure_vadd,
      ← LinearMap.image_convexHull, Measure.addHaar_image_linearMap, LinearMap.det_toLin',
      Matrix.det_fin_two]
  rfl

private noncomputable def point73 (P Q : Plane98) (s : ℝ) := (1 - s) • P + s • Q

private lemma ratio73 {P Q X : Plane98} (h : X ∈ segment ℝ P Q) :
    ∃ s ∈ Icc (0 : ℝ) 1, X = point73 P Q s ∧
      (P ≠ Q → dist P X ≤ dist X Q → s ≤ 1 / 2) := by
  obtain ⟨a, s, ha, hs, he, rfl⟩ := h
  have eq : a = 1 - s := by linarith
  subst a
  refine ⟨s, ⟨hs, by linarith⟩, rfl, fun hne hd => ?_⟩
  rw [dist_eq_norm, dist_eq_norm, show P - ((1 - s) • P + s • Q) = s • (P - Q) by module,
    show (1 - s) • P + s • Q - Q = (1 - s) • (P - Q) by module,
    norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_nonneg hs, abs_of_nonneg ha] at hd
  have hp := norm_pos_iff.mpr (sub_ne_zero.mpr hne)
  linarith [(mul_le_mul_iff_left₀ hp).mp hd]

private noncomputable def det73 (P Q R : Plane98) : ℝ :=
  (P 0 - Q 0) * (R 1 - Q 1) - (R 0 - Q 0) * (P 1 - Q 1)

private lemma scale73 {A B C X Y Z : Plane98} {r : ℝ} (hr : 0 ≤ r)
    (he : det73 X Y Z = r * det73 A B C) :
    volume (convexHull ℝ {X, Y, Z}) = ENNReal.ofReal r * volume (convexHull ℝ {A, B, C}) := by
  unfold det73 at he
  rw [area98, area98, he, abs_mul, abs_of_nonneg hr, ENNReal.ofReal_mul hr, mul_assoc]

private noncomputable def central73 (s t u : ℝ) :=
  (1 - s) * (1 - t) * (1 - u) + s * t * u

private lemma quarter73 {s t u : ℝ}
    (hs : s ≤ 1 / 2) (ht : t ≤ 1 / 2) (hu : u ≤ 1 / 2) :
    1 / 4 ≤ central73 s t u := by
  have a : 0 ≤ 1 - 2 * s := by linarith
  have b : 0 ≤ 1 - 2 * t := by linarith
  have c : 0 ≤ 1 - 2 * u := by linarith
  unfold central73
  linarith [mul_nonneg a b, mul_nonneg b c, mul_nonneg c a]

private lemma mixed73 {s t u : ℝ} (hs : s ∈ Icc (0 : ℝ) 1)
    (ht : t ∈ Icc (0 : ℝ) 1) (hu : u ∈ Icc (0 : ℝ) 1)
    (hs' : 1 / 2 ≤ s) (ht' : t ≤ 1 / 2) :
    t * (1 - s) ≤ central73 s t u := by
  have a := mul_le_mul_of_nonneg_left (show t ≤ 1 - t by linarith) (sub_nonneg.mpr hs.2)
  have b := mul_le_mul_of_nonneg_right (show 1 - s ≤ s by linarith) ht.1
  unfold central73
  linarith [mul_le_mul_of_nonneg_right a (sub_nonneg.mpr hu.2),
    mul_le_mul_of_nonneg_right b hu.1]

private lemma small73 {s t u : ℝ} (hs : s ∈ Icc (0 : ℝ) 1)
    (ht : t ∈ Icc (0 : ℝ) 1) (hu : u ∈ Icc (0 : ℝ) 1) :
    u * (1 - t) ≤ central73 s t u ∨ s * (1 - u) ≤ central73 s t u ∨
      t * (1 - s) ≤ central73 s t u := by
  by_contra! h
  have lt : central73 s t u < 1 / 4 := by
    unfold central73 at *
    linarith [h.1, h.2.1, h.2.2]
  have a (hs' : 1 / 2 ≤ s) : 1 / 2 ≤ t := by
    exact le_of_not_gt fun h' => h.2.2.not_ge (mixed73 hs ht hu hs' h'.le)
  have b (ht' : 1 / 2 ≤ t) : 1 / 2 ≤ u := by
    by_contra! h'
    have he := mixed73 ht hu hs ht' h'.le
    rw [show central73 t u s = central73 s t u by unfold central73; ring] at he
    exact h.1.not_ge he
  have c (hu' : 1 / 2 ≤ u) : 1 / 2 ≤ s := by
    by_contra! h'
    have he := mixed73 hu hs ht hu' h'.le
    rw [show central73 u s t = central73 s t u by unfold central73; ring] at he
    exact h.2.1.not_ge he
  by_cases hs' : 1 / 2 ≤ s
  · have ht' := a hs'
    have hu' := b ht'
    have he := quarter73 (s := 1 - s) (t := 1 - t) (u := 1 - u)
      (by linarith) (by linarith) (by linarith)
    unfold central73 at he lt
    linarith
  · exact lt.not_ge (quarter73 (not_le.mp hs').le
      (le_of_not_gt fun ht' => hs' (c (b ht'.le))) (le_of_not_gt fun hu' => hs' (c hu'.le)))

end

open Nat Set MeasureTheory Topology Filter

theorem putnam_1973_a1 (A B C X Y Z : EuclideanSpace ℝ (Fin 2))
(hnoncol : ¬Collinear ℝ {A, B, C})
(hX : X ∈ segment ℝ B C)
(hY : Y ∈ segment ℝ C A)
(hZ : Z ∈ segment ℝ A B)
: ((dist B X ≤ dist X C ∧ dist C Y ≤ dist Y A ∧ dist A Z ≤ dist Z B) →
volume (convexHull ℝ {X, Y, Z}) ≥ (1/4) * volume (convexHull ℝ {A, B, C})) ∧
sInf {volume (convexHull ℝ {A, Z, Y}), volume (convexHull ℝ {B, X, Z}), volume (convexHull ℝ {C, Y, X})} ≤ volume (convexHull ℝ {X, Y, Z}) := by
  obtain ⟨s, hs, rfl, hx⟩ := ratio73 hX
  obtain ⟨t, ht, rfl, hy⟩ := ratio73 hY
  obtain ⟨u, hu, rfl, hz⟩ := ratio73 hZ
  have ss := sub_nonneg.mpr hs.2
  have st := sub_nonneg.mpr ht.2
  have su := sub_nonneg.mpr hu.2
  have pos : 0 ≤ central73 s t u :=
    add_nonneg (mul_nonneg (mul_nonneg ss st) su) (mul_nonneg (mul_nonneg hs.1 ht.1) hu.1)
  rw [scale73 (A := A) (B := B) (C := C)
    (X := point73 B C s) (Y := point73 C A t) (Z := point73 A B u) pos (by
    simp only [det73, point73, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul, central73]
    ring)]
  constructor
  · rintro ⟨a, b, c⟩
    have bc : B ≠ C := by
      rintro rfl
      exact hnoncol (by simpa using collinear_pair ℝ A B)
    have ca : C ≠ A := by
      rintro rfl
      exact hnoncol (by simpa using collinear_pair ℝ B C)
    have ab : A ≠ B := by
      rintro rfl
      exact hnoncol (by simpa using collinear_pair ℝ A C)
    have he := ENNReal.ofReal_le_ofReal (quarter73 (hx bc a) (hy ca b) (hz ab c))
    rw [ENNReal.ofReal_div_of_pos (by norm_num), ENNReal.ofReal_one,
      show ENNReal.ofReal 4 = 4 by norm_num] at he
    exact mul_le_mul_of_nonneg_right he (zero_le _)
  · have hA := scale73 (A := A) (B := B) (C := C)
      (X := A) (Y := point73 A B u) (Z := point73 C A t) (mul_nonneg hu.1 st) (by
        simp only [det73, point73, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
        ring)
    have hB := scale73 (A := A) (B := B) (C := C)
      (X := B) (Y := point73 B C s) (Z := point73 A B u) (mul_nonneg hs.1 su) (by
        simp only [det73, point73, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
        ring)
    have hC := scale73 (A := A) (B := B) (C := C)
      (X := C) (Y := point73 C A t) (Z := point73 B C s) (mul_nonneg ht.1 ss) (by
        simp only [det73, point73, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
        ring)
    rw [hA, hB, hC]
    rcases small73 hs ht hu with h | h | h
    · exact le_trans (sInf_le (by simp)) (mul_le_mul_of_nonneg_right (ENNReal.ofReal_le_ofReal h) (zero_le _))
    · exact le_trans (sInf_le (by simp)) (mul_le_mul_of_nonneg_right (ENNReal.ofReal_le_ofReal h) (zero_le _))
    · exact le_trans (sInf_le (by simp)) (mul_le_mul_of_nonneg_right (ENNReal.ofReal_le_ofReal h) (zero_le _))
