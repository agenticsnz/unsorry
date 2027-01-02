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

private lemma half98 : K98.toReal ≤ 1 / 2 := by
  let T := convexHull ℝ verts98
  let R := (fun x : Fin 2 → ℝ => 1 - x) ⁻¹' T
  have hm : MeasurableSet T := (show verts98.Finite by simp [verts98]).isCompact_convexHull.measurableSet
  have hT : T ⊆ {x | (0 : Fin 2 → ℝ) ≤ x ∧ x 0 + x 1 ≤ 1} := by
    apply convexHull_min
    · intro x hx
      simp only [verts98, mem_insert_iff, mem_singleton_iff] at hx
      rcases hx with rfl | rfl | rfl <;>
        constructor <;> first | (intro i; fin_cases i <;> norm_num) | norm_num
    · rintro x ⟨hx, hx'⟩ y ⟨hy, hy'⟩ u v hu hv huv
      constructor
      · intro i
        exact add_nonneg (mul_nonneg hu (hx i)) (mul_nonneg hv (hy i))
      · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
        nlinarith [mul_le_mul_of_nonneg_left hx' hu, mul_le_mul_of_nonneg_left hy' hv]
  have inc : T ∪ R ⊆ Icc (0 : Fin 2 → ℝ) 1 := by
    have bnd (x : Fin 2 → ℝ) (h : x ∈ T) : x ∈ Icc (0 : Fin 2 → ℝ) 1 := by
      obtain ⟨h0, he⟩ := hT h
      have hu : 0 ≤ x 0 := h0 0
      have hv : 0 ≤ x 1 := h0 1
      refine ⟨h0, fun i => ?_⟩
      change x i ≤ 1
      fin_cases i <;> simp <;> linarith
    intro x hx
    rcases hx with h | h
    · exact bnd _ h
    have ⟨h1, h2⟩ := bnd (1 - x) h
    exact ⟨by simpa using sub_le_iff_le_add.mp h2, sub_nonneg.mp h1⟩
  let D : AffineSubspace ℝ (Fin 2 → ℝ) :=
    { carrier := {x | x 0 + x 1 = 1}
      smul_vsub_vadd_mem := by
        intro r x y z hx hy hz
        simp only [mem_setOf_eq, vsub_eq_sub, vadd_eq_add, Pi.add_apply, Pi.smul_apply,
          Pi.sub_apply, smul_eq_mul] at *
        linear_combination r * hx - r * hy + hz }
  have hn : D ≠ ⊤ := by
    intro h
    have hh : (0 : Fin 2 → ℝ) ∈ D := by rw [h]; trivial
    change (0 : ℝ) + 0 = 1 at hh
    norm_num at hh
  have hz : volume (T ∩ R) = 0 := by
    refine measure_mono_null (t := (D : Set (Fin 2 → ℝ))) ?_
      (Measure.addHaar_affineSubspace volume D hn)
    rintro x ⟨hx, hy⟩
    have he := (hT (show 1 - x ∈ T from hy)).2
    change 1 - x 0 + (1 - x 1) ≤ 1 at he
    change x 0 + x 1 = 1
    linarith [(hT hx).2]
  have hr : volume R = volume T :=
    (Measure.measurePreserving_sub_left volume 1).measure_preimage hm.nullMeasurableSet
  have hu : volume T + volume T ≤ 1 := by
    have h := measure_union_add_inter' (μ := volume) hm R
    rw [hz, add_zero, hr] at h
    rw [← h]
    exact (measure_mono inc).trans (by simp [Real.volume_Icc_pi])
  have hfin : volume T ≠ ⊤ := by intro h; simp [h] at hu
  have h := ENNReal.toReal_mono ENNReal.one_ne_top hu
  rw [ENNReal.toReal_add hfin hfin, ENNReal.toReal_one] at h
  change (volume T).toReal ≤ _
  linarith

end

open Set Function Metric
open scoped InnerProductSpace

theorem putnam_1998_a6 (A B C : EuclideanSpace ℝ (Fin 2))
(hint : ∀ i : Fin 2, ∃ a b c : ℤ, A i = a ∧ B i = b ∧ C i = c)
(htriangle : A ≠ B ∧ A ≠ C ∧ B ≠ C)
(harea : (dist A B + dist B C) ^ 2 < 8 * (MeasureTheory.volume (convexHull ℝ {A, B, C})).toReal + 1)
(threesquare : (EuclideanSpace ℝ (Fin 2)) → (EuclideanSpace ℝ (Fin 2)) → (EuclideanSpace ℝ (Fin 2)) → Prop)
(threesquare_def : threesquare = fun P Q R ↦ dist Q P = dist Q R ∧ ⟪P - Q, R - Q⟫_ℝ = 0)
: (threesquare A B C ∨ threesquare B C A ∨ threesquare C A B) := by
  let x := A 0 - B 0
  let y := A 1 - B 1
  let u := C 0 - B 0
  let v := C 1 - B 1
  let D := |x * v - u * y|
  let L := dist A B
  let R := dist B C
  have hL : L ^ 2 = x ^ 2 + y ^ 2 := by
    simp [L, x, y, EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq]
  have hR : R ^ 2 = u ^ 2 + v ^ 2 := by
    unfold R
    rw [dist_comm]
    simp [u, v, EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq]
  have hid : (L * R) ^ 2 = D ^ 2 + (x * u + y * v) ^ 2 := by
    rw [mul_pow, hL, hR, show D ^ 2 = (x * v - u * y) ^ 2 by exact sq_abs _]
    ring
  have hpos : 0 < L * R := mul_pos (dist_pos.mpr htriangle.1) (dist_pos.mpr htriangle.2.2)
  have hprod : D ≤ L * R := le_of_sq_le_sq (by nlinarith [sq_nonneg (x*u+y*v)]) hpos.le
  rw [area98, ENNReal.toReal_mul, ENNReal.toReal_ofReal (abs_nonneg _)] at harea
  change (L + R) ^ 2 < 8 * (D * K98.toReal) + 1 at harea
  have bound : L ^ 2 + R ^ 2 - 2 * D < 1 := by
    linarith [mul_le_mul_of_nonneg_left half98 (show 0 ≤ D from abs_nonneg _)]
  -- The deficit is an integer, so the strict bound forces it to vanish.
  have hz : L ^ 2 + R ^ 2 - 2 * D ≤ 0 := by
    rw [hL, hR] at bound ⊢
    obtain ⟨a, b, c, ha, hb, hc⟩ := hint 0
    obtain ⟨p, q, r, hp, hq, hr⟩ := hint 1
    unfold D x y u v at bound ⊢
    rw [ha, hb, hc, hp, hq, hr] at bound ⊢
    let z : ℤ := (a - b) ^ 2 + (p - q) ^ 2 + ((c - b) ^ 2 + (r - q) ^ 2) -
      2 * |(a - b) * (r - q) - (c - b) * (p - q)|
    have eqz : (z : ℝ) = ((a : ℝ) - b) ^ 2 + ((p : ℝ) - q) ^ 2 +
        (((c : ℝ) - b) ^ 2 + ((r : ℝ) - q) ^ 2) -
        2 * |((a : ℝ) - b) * (r - (q : ℝ)) - (c - (b : ℝ)) * (p - (q : ℝ))| := by
      unfold z
      push_cast
      rfl
    rw [← eqz] at bound ⊢
    have hz : z < 1 := by exact_mod_cast bound
    exact_mod_cast (show z ≤ 0 by omega)
  have eq : L = R := by nlinarith [sq_nonneg (L - R)]
  have he : D = L * R := by nlinarith [sq_nonneg (L - R)]
  have ho : x * u + y * v = 0 := by rw [he] at hid; nlinarith
  left
  rw [threesquare_def]
  constructor
  · rw [dist_comm]
    exact eq
  · unfold x y u v at ho
    simp only [PiLp.inner_apply, Fin.sum_univ_two, PiLp.sub_apply, RCLike.inner_apply,
      conj_trivial]
    linarith
