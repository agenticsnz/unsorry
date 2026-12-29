import Mathlib

section

private abbrev PlaneB := EuclideanSpace ℝ (Fin 2)

private noncomputable def dotB (x y : PlaneB) := x 0 * y 0 + x 1 * y 1

private lemma distB (x y : PlaneB) :
    dist x y ^ 2 = dotB x x + dotB y y - 2 * dotB x y := by
  simp only [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs, dotB]
  ring

private lemma atOrigin (x : PlaneB) : dist 0 x ^ 2 = dotB x x := by
  rw [distB]
  simp [dotB]

-- The Gram determinant of three planar vectors vanishes.
private lemma gramB (x y z : PlaneB) :
    dotB x x * dotB y y * dotB z z + 2 * dotB x y * dotB x z * dotB y z -
      dotB x x * dotB y z ^ 2 - dotB y y * dotB x z ^ 2 - dotB z z * dotB x y ^ 2 = 0 := by
  unfold dotB
  ring

private lemma sideIdentity (A B C P : PlaneB)
    (hA : dist 0 A = 1) (hB : dist 0 B = 1) (hC : dist 0 C = 1)
    (he : dist A B = dist A C) (he' : dist A B = dist B C) (hne : dist A B ≠ 0) :
    4 * dist P A ^ 2 * dist P C ^ 2 -
      (dist P A ^ 2 + dist P C ^ 2 - dist P B ^ 2) ^ 2 =
        3 * (1 - dist 0 P ^ 2) ^ 2 := by
  have ha : dotB A A = 1 := by rw [← atOrigin, hA, one_pow]
  have hb : dotB B B = 1 := by rw [← atOrigin, hB, one_pow]
  have hc : dotB C C = 1 := by rw [← atOrigin, hC, one_pow]
  have hac : dotB A C = dotB A B := by
    have e := congrArg (fun t : ℝ => t ^ 2) he
    dsimp only at e
    rw [distB, distB, hb, hc] at e
    linarith
  have hbc : dotB B C = dotB A B := by
    have e := congrArg (fun t : ℝ => t ^ 2) he'
    dsimp only at e
    rw [distB, distB, ha, hc] at e
    linarith
  have hne' : 1 - dotB A B ≠ 0 := by
    have h := pow_ne_zero 2 hne
    rw [distB, ha, hb] at h
    intro e
    apply h
    linarith
  have hab : dotB A B = -1 / 2 := by
    have g := gramB A B C
    rw [ha, hb, hc, hac, hbc] at g
    have h : (1 - dotB A B) ^ 2 * (1 + 2 * dotB A B) = 0 := by linarith
    have := (mul_eq_zero.mp h).resolve_left (pow_ne_zero 2 hne')
    linarith
  have hsum : (A 0 + B 0 + C 0) ^ 2 + (A 1 + B 1 + C 1) ^ 2 = 0 := by
    unfold dotB at ha hb hc hab hac hbc
    linarith
  have h₀ : A 0 + B 0 + C 0 = 0 := by nlinarith [sq_nonneg (A 1 + B 1 + C 1)]
  have h₁ : A 1 + B 1 + C 1 = 0 := by nlinarith [sq_nonneg (A 0 + B 0 + C 0)]
  have hpc : dotB P C = -dotB P A - dotB P B := by
    unfold dotB
    linear_combination P 0 * h₀ + P 1 * h₁
  have g := gramB P A B
  rw [ha, hb, hab] at g
  rw [atOrigin, distB P A, distB P C, distB P B, ha, hb, hc, hpc]
  linarith

private noncomputable def vecB (x y : ℝ) : PlaneB := !₂[x, y]

private lemma coordsB (x y u v : ℝ) :
    dist (vecB x y) (vecB u v) ^ 2 = (x - u) ^ 2 + (y - v) ^ 2 := by
  simp [vecB, EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq]

private noncomputable def baseB : Set PlaneB :=
  convexHull ℝ {0, vecB 1 0, vecB 0 1}

private lemma volumeB (a u v : ℝ) :
    MeasureTheory.volume (convexHull ℝ {(0 : PlaneB), vecB a 0, vecB u v}) =
      ENNReal.ofReal |a * v| * MeasureTheory.volume baseB := by
  let M : Matrix (Fin 2) (Fin 2) ℝ := !![a, u; 0, v]
  let L := Matrix.toEuclideanLin M
  have detL : LinearMap.det L = a * v := by
    unfold L
    rw [Matrix.toEuclideanLin_eq_toLin, LinearMap.det_toLin]
    simp [M, Matrix.det_fin_two]
  have h₁ : L (vecB 1 0) = vecB a 0 := by
    ext i
    fin_cases i <;> simp [vecB, L, M, Matrix.toEuclideanLin_apply]
  have h₂ : L (vecB 0 1) = vecB u v := by
    ext i
    fin_cases i <;> simp [vecB, L, M, Matrix.toEuclideanLin_apply]
  have e : L '' baseB = convexHull ℝ {(0 : PlaneB), vecB a 0, vecB u v} := by
    rw [baseB, LinearMap.image_convexHull, Set.image_insert_eq, Set.image_insert_eq,
      Set.image_singleton, map_zero, h₁, h₂]
  rw [← e, MeasureTheory.Measure.addHaar_image_linearMap, detL]

end

open MvPolynomial Set Nat

theorem putnam_2003_b5 (A B C : EuclideanSpace ℝ (Fin 2))
(hABC : dist 0 A = 1 ∧ dist 0 B = 1 ∧ dist 0 C = 1 ∧ dist A B = dist A C ∧ dist A B = dist B C ∧ dist A B ≠ 0)
: (∃ f : ℝ → ℝ, ∀ P : EuclideanSpace ℝ (Fin 2), dist 0 P < 1 → ∃ X Y Z : EuclideanSpace ℝ (Fin 2),
      dist X Y = dist P A ∧ dist Y Z = dist P B ∧ dist X Z = dist P C ∧
      (MeasureTheory.volume (convexHull ℝ {X, Y, Z})).toReal = f (dist 0 P)) := by
  obtain ⟨hA, hB, hC, he, he', hne⟩ := hABC
  let d (r : ℝ) := Real.sqrt 3 * (1 - r ^ 2) / 2
  refine ⟨fun r => (ENNReal.ofReal |d r| * MeasureTheory.volume baseB).toReal, ?_⟩
  intro P hp
  let a := dist P A
  let b := dist P B
  let c := dist P C
  have ha : a ≠ 0 := by
    intro h
    have e : P = A := dist_eq_zero.mp h
    rw [e, hA] at hp
    exact lt_irrefl _ hp
  let u := (a ^ 2 + c ^ 2 - b ^ 2) / (2 * a)
  let v := d (dist 0 P) / a
  have hu : 2 * a * u = a ^ 2 + c ^ 2 - b ^ 2 := by unfold u; field_simp
  have hv : a * v = d (dist 0 P) := by unfold v; field_simp
  have hs : 4 * a ^ 2 * c ^ 2 - (a ^ 2 + c ^ 2 - b ^ 2) ^ 2 = 4 * d (dist 0 P) ^ 2 := by
    rw [sideIdentity A B C P hA hB hC he he' hne]
    unfold d
    rw [div_pow, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]
    ring
  have hc : u ^ 2 + v ^ 2 = c ^ 2 := by
    rw [← hu, ← hv] at hs
    apply mul_left_cancel₀ (pow_ne_zero 2 ha)
    linarith
  have hb : (a - u) ^ 2 + (0 - v) ^ 2 = b ^ 2 := by linarith
  have hzero : (0 : PlaneB) = vecB 0 0 := by ext i; fin_cases i <;> simp [vecB]
  refine ⟨0, vecB a 0, vecB u v, ?_, ?_, ?_, ?_⟩
  · apply (sq_eq_sq₀ dist_nonneg dist_nonneg).mp
    change dist (0 : PlaneB) (vecB a 0) ^ 2 = a ^ 2
    rw [hzero, coordsB]
    ring
  · apply (sq_eq_sq₀ dist_nonneg dist_nonneg).mp
    rw [coordsB]
    exact hb
  · apply (sq_eq_sq₀ dist_nonneg dist_nonneg).mp
    rw [hzero, coordsB, zero_sub, zero_sub, neg_sq, neg_sq]
    exact hc
  · rw [volumeB, hv]
