import Mathlib

private lemma power_along_line (A B P : EuclideanSpace ℝ (Fin 2)) (r t : ℝ)
    (hPA : dist P A = r) (hPB : dist P B = r) :
    dist (A + t • (B - A)) P ^ 2 - r ^ 2 = (t ^ 2 - t) * dist B A ^ 2 := by
  have h1 : ∀ U V : EuclideanSpace ℝ (Fin 2),
      dist U V ^ 2 = (U 0 - V 0) ^ 2 + (U 1 - V 1) ^ 2 := fun U V => by
    rw [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two]
    simp [Real.dist_eq, sq_abs]
  have hA : (P 0 - A 0) ^ 2 + (P 1 - A 1) ^ 2 = r ^ 2 := by rw [← h1, hPA]
  have hB : (P 0 - B 0) ^ 2 + (P 1 - B 1) ^ 2 = r ^ 2 := by rw [← h1, hPB]
  rw [h1, h1]
  simp only [PiLp.add_apply, PiLp.smul_apply, PiLp.sub_apply, smul_eq_mul]
  linear_combination (1 - t) * hA + t * hB

theorem power_of_point_const_along_chord
    (A B X P1 P2 : EuclideanSpace ℝ (Fin 2)) (r1 r2 : ℝ) (hAB : A ≠ B)
    (hX : Collinear ℝ ({X, A, B} : Set (EuclideanSpace ℝ (Fin 2))))
    (hP1A : dist P1 A = r1) (hP1B : dist P1 B = r1)
    (hP2A : dist P2 A = r2) (hP2B : dist P2 B = r2) :
    dist X P1 ^ 2 - r1 ^ 2 = dist X P2 ^ 2 - r2 ^ 2 := by
  rw [collinear_iff_exists_forall_eq_smul_vadd] at hX
  rcases hX with ⟨p, v, hv⟩
  obtain ⟨rX, hXr⟩ := hv X (by simp)
  obtain ⟨rA, hAr⟩ := hv A (by simp)
  obtain ⟨rB, hBr⟩ := hv B (by simp)
  have hne : rB - rA ≠ 0 := by
    intro h
    apply hAB
    have heq : rA = rB := by linarith
    rw [hAr, hBr, heq]
  let t : ℝ := (rX - rA) / (rB - rA)
  have hXt : X = A + t • (B - A) := by
    rw [hXr, hAr, hBr]
    simp only [vadd_eq_add, add_sub_add_right_eq_sub, ← sub_smul, smul_smul, t]
    have hmul : (rX - rA) / (rB - rA) * (rB - rA) = rX - rA := div_mul_cancel₀ _ hne
    rw [hmul, sub_smul]
    abel
  rw [hXt, power_along_line A B P1 r1 t hP1A hP1B, power_along_line A B P2 r2 t hP2A hP2B]
