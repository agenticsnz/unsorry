import Mathlib

section

open EuclideanGeometry
open scoped InnerProductSpace

private abbrev Space72 := EuclideanSpace ℝ (Fin 3)
private noncomputable def side72 (P Q : Space72) := (dist P Q)⁻¹ • (Q - P)

private lemma unit72 {P Q : Space72} (h : P ≠ Q) : ‖side72 P Q‖ = 1 := by
  rw [side72, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (dist_pos.mpr h)),
    ← dist_eq_norm, dist_comm Q P, inv_mul_cancel₀ (dist_pos.mpr h).ne']

private lemma length72 {P Q : Space72} (h : P ≠ Q) :
    dist P Q • side72 P Q = Q - P := smul_inv_smul₀ (dist_pos.mpr h).ne' _

private lemma cos72 (P Q R : Space72) :
    ⟪side72 P Q, side72 Q R⟫_ℝ = -Real.cos (∠ P Q R) := by
  rw [side72, side72, real_inner_smul_left, real_inner_smul_right,
    EuclideanGeometry.angle, vsub_eq_sub, vsub_eq_sub, InnerProductGeometry.cos_angle,
    ← dist_eq_norm, ← dist_eq_norm, dist_comm R Q, ← neg_sub P Q, inner_neg_left]
  simp only [div_eq_mul_inv, mul_inv]
  ring

private lemma ortho72 (u v w z : Space72) (a b c d : ℝ)
    (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) (hw : ‖w‖ = 1) (hz : ‖z‖ = 1)
    (h1 : ⟪u,v⟫_ℝ = ⟪w,z⟫_ℝ) (h2 : ⟪v,w⟫_ℝ = ⟪z,u⟫_ℝ)
    (hs : a • u + b • v + c • w + d • z = 0) :
    (a-c) • (u-w) + (b-d) • (v-z) = 0 := by
  have h3 : ⟪u-w,u+w⟫_ℝ = 0 := by
    simp only [inner_sub_left, inner_add_right, real_inner_self_eq_norm_sq, hu, hw]
    rw [real_inner_comm w u]
    ring
  have h4 : ⟪v-z,v+z⟫_ℝ = 0 := by
    simp only [inner_sub_left, inner_add_right, real_inner_self_eq_norm_sq, hv, hz]
    rw [real_inner_comm z v]
    ring
  have h5 : ⟪u-w,v+z⟫_ℝ = 0 := by
    simp only [inner_sub_left, inner_add_right]
    linarith [real_inner_comm u z, real_inner_comm w v]
  have h6 : ⟪v-z,u+w⟫_ℝ = 0 := by
    simp only [inner_sub_left, inner_add_right]
    linarith [real_inner_comm u v, real_inner_comm w z]
  let X := (a-c) • (u-w) + (b-d) • (v-z)
  let Y := (a+c) • (u+w) + (b+d) • (v+z)
  have he : X + Y = 0 := by
    calc
      _ = (2 : ℝ) • (a • u + b • v + c • w + d • z) := by unfold X Y; module
      _ = 0 := by rw [hs, smul_zero]
  have ho : ⟪X,Y⟫_ℝ = 0 := by
    unfold X Y
    rw [inner_add_left, inner_add_right, inner_add_right]
    simp only [real_inner_smul_left, real_inner_smul_right, h3, h4, h5, h6, mul_zero, add_zero]
  have h := congrArg (fun t => ⟪X,t⟫_ℝ) he
  change ⟪X,X+Y⟫_ℝ = ⟪X,0⟫_ℝ at h
  rw [inner_add_right, ho, add_zero, inner_zero_right, inner_self_eq_zero] at h
  exact h

private lemma relation72 {A B C D : Space72} (hi : AffineIndependent ℝ ![A,B,C,D])
    {p q r s : ℝ}
    (h : p • (B-A) + q • (C-B) + r • (D-C) + s • (A-D) = 0) :
    p = r ∧ q = s := by
  let w : Fin 4 → ℝ := ![s-p,p-q,q-r,r-s]
  have hw : ∑ i, w i = 0 := by simp [w, Fin.sum_univ_succ]
  have hz : Finset.univ.weightedVSub ![A,B,C,D] w = 0 := by
    rw [Finset.weightedVSub_eq_weightedVSubOfPoint_of_sum_eq_zero _ _ _ hw (0 : Space72),
      Finset.weightedVSubOfPoint_apply]
    simp [Fin.sum_univ_succ, w, vsub_eq_sub]
    linear_combination (norm := module) h
  have h0 : s-p = 0 := hi _ _ hw hz 0 (Finset.mem_univ _)
  have h1 : p-q = 0 := hi _ _ hw hz 1 (Finset.mem_univ _)
  have h2 : q-r = 0 := hi _ _ hw hz 2 (Finset.mem_univ _)
  constructor <;> linarith

end

open EuclideanGeometry Set Metric

theorem putnam_1972_b5 (A B C D : EuclideanSpace ℝ (Fin 3))
(hnonplanar : ¬Coplanar ℝ {A, B, C, D})
(hangles : ∠ A B C = ∠ C D A ∧ ∠ B C D = ∠ D A B)
: dist A B = dist C D ∧ dist B C = dist D A := by
  have hi : AffineIndependent ℝ ![A,B,C,D] := by
    rw [affineIndependent_iff_not_finrank_vectorSpan_le ℝ _ (n := 2) (by simp)]
    rw [coplanar_iff_finrank_le_two] at hnonplanar
    have hr : Set.range ![A,B,C,D] = {A,B,C,D} := by
      ext x
      simp [or_comm, or_left_comm]
    rw [hr]
    exact hnonplanar
  have hab : A ≠ B := fun h => (by decide : (0 : Fin 4) ≠ 1) (hi.injective h)
  have hbc : B ≠ C := fun h => (by decide : (1 : Fin 4) ≠ 2) (hi.injective h)
  have hcd : C ≠ D := fun h => (by decide : (2 : Fin 4) ≠ 3) (hi.injective h)
  have hda : D ≠ A := fun h => (by decide : (3 : Fin 4) ≠ 0) (hi.injective h)
  let a := dist A B
  let b := dist B C
  let c := dist C D
  let d := dist D A
  have ho := ortho72 _ _ _ _ a b c d (unit72 hab) (unit72 hbc) (unit72 hcd) (unit72 hda)
    (by rw [cos72, cos72, hangles.1]) (by rw [cos72, cos72, hangles.2]) (by
      unfold a b c d
      rw [length72 hab, length72 hbc, length72 hcd, length72 hda]
      abel)
  have he := relation72 hi (p := (a-c)*a⁻¹) (q := (b-d)*b⁻¹) (r := -(a-c)*c⁻¹)
    (s := -(b-d)*d⁻¹) (by
      unfold side72 at ho
      refine Eq.trans ?_ ho
      unfold a b c d
      module)
  have aux (x y : ℝ) (hx : 0 < x) (hy : 0 < y)
      (h : (x-y)*x⁻¹ = -(x-y)*y⁻¹) : x = y := by
    have h0 : (x-y) * (x⁻¹+y⁻¹) = 0 := by linarith
    exact sub_eq_zero.mp ((mul_eq_zero.mp h0).resolve_right (by positivity))
  exact ⟨aux a c (dist_pos.mpr hab) (dist_pos.mpr hcd) he.1,
    aux b d (dist_pos.mpr hbc) (dist_pos.mpr hda) he.2⟩
