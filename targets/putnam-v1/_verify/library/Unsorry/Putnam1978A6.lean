import Mathlib

section

-- For two distinct centers, the projection on their joining line is fixed.
-- The sign of the perpendicular component then determines the point.
private lemma commonUnit (S : Finset (EuclideanSpace ℝ (Fin 2)))
    (p q : EuclideanSpace ℝ (Fin 2)) (hpq : p ≠ q) :
    (S.filter fun r => dist r p = 1 ∧ dist r q = 1).card ≤ 2 := by
  classical
  let a := q 0 - p 0
  let b := q 1 - p 1
  let x (r : EuclideanSpace ℝ (Fin 2)) := r 0 - p 0
  let y (r : EuclideanSpace ℝ (Fin 2)) := r 1 - p 1
  let u r := a*x r + b*y r
  let v r := a*y r - b*x r
  let d := a^2+b^2
  have ds (r s : EuclideanSpace ℝ (Fin 2)) :
      dist r s ^ 2 = (r 0 - s 0)^2 + (r 1 - s 1)^2 := by
    rw [PiLp.dist_sq_eq_of_L2, Fin.sum_univ_two]
    simp [Real.dist_eq, sq_abs]
  have hd : d ≠ 0 := by
    have h := pow_ne_zero 2 (dist_ne_zero.mpr hpq.symm)
    rw [ds] at h
    exact h
  have eq (r) (h : dist r p = 1 ∧ dist r q = 1) :
      u r = d/2 ∧ (v r)^2 = d-(d/2)^2 := by
    have g : (x r)^2 + (y r)^2 = 1 := by
      unfold x y
      rw [← ds, h.1, one_pow]
    have l : (x r-a)^2 + (y r-b)^2 = 1 := by
      unfold x y a b
      rw [sub_sub_sub_cancel_right,sub_sub_sub_cancel_right,← ds,h.2,one_pow]
    have c : u r = d/2 := by unfold u d; linarith
    refine ⟨c,?_⟩
    rw [← c]
    have e : (v r)^2 + (u r)^2 = d * ((x r)^2 + (y r)^2) := by
      unfold v u d
      ring
    rw [g] at e
    linarith
  let side r := decide (0 ≤ v r)
  suffices h : (S.filter fun r => dist r p = 1 ∧ dist r q = 1).card ≤
      (Finset.univ : Finset Bool).card by simpa using h
  refine Finset.card_le_card_of_injOn side (fun _ _ => by simp) ?_
  intro r hr s hs e
  have er := eq r (Finset.mem_filter.mp hr).2
  have es := eq s (Finset.mem_filter.mp hs).2
  have hu := er.1.trans es.1.symm
  have hv : v r = v s := by
    have h : 0 ≤ v r ↔ 0 ≤ v s := by simpa [side] using e
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp (er.2.trans es.2.symm) with hh|hh
    · exact hh
    by_cases z : 0 ≤ v r
    · linarith [h.mp z]
    · linarith [h.not.mp z]
  have hx : x r = x s := by
    apply mul_left_cancel₀ hd
    unfold d
    unfold u at hu
    unfold v at hv
    linear_combination a * hu - b * hv
  have hy : y r = y s := by
    apply mul_left_cancel₀ hd
    unfold d
    unfold u at hu
    unfold v at hv
    linear_combination b * hu + a * hv
  ext i
  fin_cases i
  · exact sub_left_inj.mp hx
  · exact sub_left_inj.mp hy

end

open Set Real

theorem putnam_1978_a6 (S : Finset (EuclideanSpace ℝ (Fin 2)))
(n : ℕ)
(hn : n = S.card)
(npos : n > 0)
: ({pair : Set (EuclideanSpace ℝ (Fin 2)) | ∃ P ∈ S, ∃ Q ∈ S, pair = {P, Q} ∧ dist P Q = 1}.ncard < 2 * (n : ℝ) ^ ((3 : ℝ) / 2)) := by
  classical
  let g (r p : EuclideanSpace ℝ (Fin 2)) := if dist r p = 1 then (1:ℕ) else 0
  let D r := ∑ p ∈ S, g r p
  let E := ∑ r ∈ S, D r
  have bound (p q) : ∑ r ∈ S, g r p * g r q ≤ 2 + (if q=p then n else 0) := by
    by_cases h : p=q
    · subst q
      rw [if_pos rfl]
      calc
        _ ≤ ∑ _r ∈ S, 1 := Finset.sum_le_sum fun r _ => by unfold g; split <;> decide
        _ ≤ _ := by simp [hn]
    · rw [if_neg (Ne.symm h),add_zero]
      have b := commonUnit S p q h
      rw [Finset.card_filter] at b
      refine le_trans (Finset.sum_le_sum ?_) b
      intro r _
      unfold g
      by_cases a : dist r p = 1 <;> by_cases b : dist r q = 1 <;> simp [a,b]
  have total : ∑ r ∈ S, (D r)^2 ≤ 3*n^2 := by
    calc
      _ = ∑ r ∈ S, ∑ p ∈ S, ∑ q ∈ S, g r p * g r q := by
        refine Finset.sum_congr rfl fun r _ => ?_
        rw [sq]
        unfold D
        rw [Finset.sum_mul]
        simp_rw [Finset.mul_sum]
      _ = ∑ p ∈ S, ∑ q ∈ S, ∑ r ∈ S, g r p * g r q := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun _ _ => Finset.sum_comm
      _ ≤ ∑ p ∈ S, ∑ q ∈ S, (2 + (if q=p then n else 0)) :=
        Finset.sum_le_sum fun p _ => Finset.sum_le_sum fun q _ => bound p q
      _ = ∑ _p ∈ S, (2*n+n) := by
        refine Finset.sum_congr rfl fun p hp => ?_
        rw [Finset.sum_add_distrib]
        simp [hp,hn,mul_comm]
      _ = 3*n^2 := by rw [Finset.sum_const, ← hn, smul_eq_mul]; ring
  have count : {pair : Set (EuclideanSpace ℝ (Fin 2)) |
      ∃ p ∈ S, ∃ q ∈ S, pair = {p,q} ∧ dist p q = 1}.ncard ≤ E := by
    let W p := (S.filter fun q => dist p q = 1).image (fun q => ({p,q} : Set _))
    have eq : {pair : Set (EuclideanSpace ℝ (Fin 2)) |
        ∃ p ∈ S, ∃ q ∈ S, pair = {p,q} ∧ dist p q = 1} = ↑(S.biUnion W) := by
      ext pair
      simp only [Set.mem_setOf_eq, Finset.mem_coe, Finset.mem_biUnion, W,
        Finset.mem_image, Finset.mem_filter]
      constructor
      · rintro ⟨p,hp,q,hq,rfl,e⟩
        exact ⟨p,hp,q,⟨hq,e⟩,rfl⟩
      · rintro ⟨p,hp,q,⟨hq,e⟩,rfl⟩
        exact ⟨p,hp,q,hq,rfl,e⟩
    rw [eq, Set.ncard_coe_finset]
    refine Finset.card_biUnion_le.trans (Finset.sum_le_sum fun p _ => ?_)
    unfold W
    refine Finset.card_image_le.trans_eq ?_
    rw [Finset.card_filter]
  have hcs : E^2 ≤ n * ∑ r ∈ S, (D r)^2 := by
    simpa [E, hn] using Finset.sum_mul_sq_le_sq_mul_sq S (fun _ => (1:ℕ)) D
  have nat : E^2 < 4*n^3 := by
    refine lt_of_le_of_lt (hcs.trans (Nat.mul_le_mul_left _ total)) ?_
    nlinarith [show 0 < n^3 by positivity]
  refine lt_of_le_of_lt (Nat.cast_le.mpr count) ?_
  have h : (E:ℝ)^2 < 4*(n:ℝ)^3 := by exact_mod_cast nat
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [mul_pow, ← Real.rpow_mul_natCast (by positivity)]
  norm_num
  linarith
