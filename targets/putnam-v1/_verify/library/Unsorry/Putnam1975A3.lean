import Mathlib

open Polynomial
-- Keep both tuple patterns of the benchmark answer verbatim, including unused coordinates.
set_option linter.unusedVariables false in
noncomputable abbrev putnam_1975_a3_solution : ((ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ)) × ((ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ)) := (fun (a, b, c) => ((a/b)^(1/(b - a)), (1 - ((a/b)^(1/(b - a)))^b)^(1/b), 0), fun (a, b, c) => (0, (1 - ((b/c)^(1/(c - b)))^b)^(1/b), (b/c)^(1/(c - b))))

theorem putnam_1975_a3 (a b c : ℝ)
(hi : 0 < a ∧ a < b ∧ b < c)
(P : (ℝ × ℝ × ℝ) → Prop)
(f : (ℝ × ℝ × ℝ) → ℝ)
(hP : P = fun (x, y, z) => x ≥ 0 ∧ y ≥ 0 ∧ z ≥ 0 ∧ x^b + y^b + z^b = 1)
(hf : f = fun (x, y, z) => x^a + y^b + z^c)
: (P (putnam_1975_a3_solution.1 (a, b, c)) ∧ ∀ x y z : ℝ, P (x, y, z) →
f (x, y, z) ≤ f (putnam_1975_a3_solution.1 (a, b, c))) ∧
(P (putnam_1975_a3_solution.2 (a, b, c)) ∧ ∀ x y z : ℝ, P (x, y, z) →
f (x, y, z) ≥ f (putnam_1975_a3_solution.2 (a, b, c))) := by
  obtain ⟨ha, hab, hbc⟩ := hi
  have hb := ha.trans hab
  have hc := hb.trans hbc
  let t (u v : ℝ) := (u/v)^(1/(v-u))
  -- Apply the tangent inequality to the concave power with exponent u/v.
  have peak (u v : ℝ) (hu : 0 < u) (huv : u < v) :
      0 < t u v ∧ t u v ≤ 1 ∧
      ∀ x : ℝ, 0 ≤ x → x^u - x^v ≤ t u v ^ u - t u v ^ v := by
    have hv := hu.trans huv
    have hr := div_pos hu hv
    have hr1 := (div_le_one hv).mpr huv.le
    have hdiff := sub_pos.mpr huv
    have ht : 0 < t u v := Real.rpow_pos_of_pos hr _
    refine ⟨ht, Real.rpow_le_one hr.le hr1 (by positivity), ?_⟩
    intro x hx
    have e : u/v = t u v ^ v / t u v ^ u := by
      rw [← Real.rpow_sub ht]
      unfold t
      rw [one_div, Real.rpow_inv_rpow hr.le hdiff.ne']
    have hun := Real.rpow_pos_of_pos ht u
    have hvn := Real.rpow_pos_of_pos ht v
    have h := rpow_one_add_le_one_add_mul_self
      (show -1 ≤ (x/t u v)^v - 1 by
        linarith [Real.rpow_nonneg (div_nonneg hx ht.le) v]) hr.le hr1
    rw [add_sub_cancel, ← Real.rpow_mul (div_nonneg hx ht.le),
      mul_div_cancel₀ _ hv.ne', Real.div_rpow hx ht.le, Real.div_rpow hx ht.le, e] at h
    field_simp at h
    linarith
  obtain ⟨hp, hp1, maxp⟩ := peak a b ha hab
  obtain ⟨hq, hq1, maxq⟩ := peak b c hb hbc
  let y (x : ℝ) := (1-x^b)^(1/b)
  have fill (x : ℝ) (hx : 0 < x) (hx1 : x ≤ 1) :
      0 ≤ y x ∧ y x ^ b = 1-x^b := by
    have hs := sub_nonneg.mpr (Real.rpow_le_one hx.le hx1 hb.le)
    unfold y
    rw [one_div, Real.rpow_inv_rpow hs hb.ne']
    exact ⟨Real.rpow_nonneg hs _, rfl⟩
  obtain ⟨hpy, hpe⟩ := fill _ hp hp1
  obtain ⟨hqy, hqe⟩ := fill _ hq hq1
  have bound (x y' z : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y') (hz : 0 ≤ z)
      (e : x^b + y'^b + z^b = 1) : x ≤ 1 ∧ z ≤ 1 := by
    have ex := Real.rpow_nonneg hx b
    have ey := Real.rpow_nonneg hy b
    have ez := Real.rpow_nonneg hz b
    constructor
    · rw [← Real.rpow_le_rpow_iff hx zero_le_one hb, Real.one_rpow]
      linarith
    · rw [← Real.rpow_le_rpow_iff hz zero_le_one hb, Real.one_rpow]
      linarith
  subst P f
  dsimp only [putnam_1975_a3_solution]
  constructor
  · refine ⟨⟨hp.le, hpy, le_rfl, ?_⟩, ?_⟩
    · rw [Real.zero_rpow hb.ne', hpe]
      unfold t
      ring
    · rintro x y' z ⟨hx, hy, hz, e⟩
      have hz1 := (bound x y' z hx hy hz e).2
      have zle := Real.rpow_le_rpow_of_exponent_ge' hz hz1 hb.le hbc.le
      rw [Real.zero_rpow hc.ne', hpe]
      have xm := maxp x hx
      unfold t at xm
      linarith
  · refine ⟨⟨le_rfl, hqy, hq.le, ?_⟩, ?_⟩
    · rw [Real.zero_rpow hb.ne', hqe]
      unfold t
      ring
    · rintro x y' z ⟨hx, hy, hz, e⟩
      have hx1 := (bound x y' z hx hy hz e).1
      have xle := Real.rpow_le_rpow_of_exponent_ge' hx hx1 ha.le hab.le
      rw [Real.zero_rpow ha.ne', hqe]
      have zm := maxq z hz
      unfold t at zm
      linarith
