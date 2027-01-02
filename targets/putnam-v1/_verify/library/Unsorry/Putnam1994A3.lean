import Mathlib

open Filter Topology

theorem putnam_1994_a3 (T : Set (EuclideanSpace ℝ (Fin 2)))
(hT : T = convexHull ℝ {!₂[0,0], !₂[1,0], !₂[0,1]})
(Tcolors : T → Fin 4)
: ∃ p q : T, Tcolors p = Tcolors q ∧ dist p.1 q.1 ≥ 2 - Real.sqrt 2 := by
  by_contra! small
  have ht : 0 ≤ Real.sqrt 2 - 1 := by
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num), Real.sqrt_nonneg 2]
  have hu : 0 ≤ 2 - Real.sqrt 2 := by
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)]
  let A : T := ⟨!₂[0,0], by rw [hT]; exact subset_convexHull ℝ _ (by simp)⟩
  let B : T := ⟨!₂[1,0], by rw [hT]; exact subset_convexHull ℝ _ (by simp)⟩
  let C : T := ⟨!₂[0,1], by rw [hT]; exact subset_convexHull ℝ _ (by simp)⟩
  have convex : Convex ℝ T := by rw [hT]; exact convex_convexHull ℝ _
  let mix (p q : T) : T := ⟨(Real.sqrt 2 - 1) • p.1 + (2 - Real.sqrt 2) • q.1,
    convex p.2 q.2 ht hu (by ring)⟩
  let U := mix B C
  let V := mix C B
  let G := mix B A
  let H := mix C A
  have far (p q : T) (h : (2 - Real.sqrt 2)^2 ≤
      (p.1 0 - q.1 0)^2 + (p.1 1 - q.1 1)^2) : Tcolors p ≠ Tcolors q := by
    intro eq
    apply (small p q eq).not_ge
    apply le_of_sq_le_sq _ dist_nonneg
    simpa only [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs] using h
  -- Each of U and V is far from all three vertices, so both take the fourth color.
  have fourth (a b c x y : Fin 4) (ab : a ≠ b) (ac : a ≠ c) (bc : b ≠ c)
      (xa : x ≠ a) (xb : x ≠ b) (xc : x ≠ c)
      (ya : y ≠ a) (yb : y ≠ b) (yc : y ≠ c) : x = y := by
    omega
  have ge : (7:ℝ)/5 ≤ Real.sqrt 2 := by
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num), Real.sqrt_nonneg 2]
  have le : Real.sqrt 2 ≤ (3:ℝ)/2 := by
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)]
  have sqr := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have bc : Tcolors B ≠ Tcolors C := by
    apply far
    norm_num [B,C]
    linarith only [ge,le,sqr]
  have ub : Tcolors U ≠ Tcolors B := by
    apply far
    norm_num [U,mix,B,C]
    linarith only [ge,le,sqr]
  have uc : Tcolors U ≠ Tcolors C := by
    apply far
    norm_num [U,mix,B,C]
    linarith only [ge,le,sqr]
  have uv : Tcolors U = Tcolors V := by
    refine fourth (Tcolors A) (Tcolors B) (Tcolors C) _ _
      (far A B ?_) (far A C ?_) bc (far U A ?_) ub uc
      (far V A ?_) (far V B ?_) (far V C ?_)
    all_goals norm_num [A,B,C,U,V,mix]
    all_goals try rw [abs_of_nonneg hu]
    all_goals linarith only [ge,le,sqr]
  -- The two points on the legs must both avoid the colors of B, C and U.
  have gh : Tcolors G = Tcolors H := by
    refine fourth (Tcolors B) (Tcolors C) (Tcolors U) _ _ bc ub.symm uc.symm
      (far G B ?_) (far G C ?_) (far G U ?_) (far H B ?_) (far H C ?_) ?_
    all_goals try rw [uv]; apply far
    all_goals norm_num [G,H,A,B,C,U,V,mix]
    all_goals linarith only [ge,le,sqr]
  apply far G H _ gh
  norm_num [G,H,mix,A,B,C]
  linarith only [ge,le,sqr]
