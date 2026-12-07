import Mathlib

open Matrix Filter Topology Set Nat

theorem putnam_1969_b6 (A : Matrix (Fin 3) (Fin 2) ℝ)
    (B : Matrix (Fin 2) (Fin 3) ℝ)
    (p : Fin 3 → Fin 3 → ℝ)
    (hp : p 0 0 = 8 ∧ p 0 1 = 2 ∧ p 0 2 = -2 ∧
      p 1 0 = 2 ∧ p 1 1 = 5 ∧ p 1 2 = 4 ∧
      p 2 0 = -2 ∧ p 2 1 = 4 ∧ p 2 2 = 5)
    (hAB : A * B = Matrix.of p) :
    B * A = 9 * (1 : Matrix (Fin 2) (Fin 2) ℝ) := by
  rcases hp with ⟨h00, h01, h02, h10, h11, h12, h20, h21, h22⟩
  let P : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of p
  have hPsq : P * P = (9 : ℝ) • P := by
    ext i j
    simp only [Matrix.mul_apply, Matrix.smul_apply, smul_eq_mul, Fin.sum_univ_three, P,
      Matrix.of_apply]
    fin_cases i <;> fin_cases j <;>
      norm_num [show (⟨2, by decide⟩ : Fin 3) = 2 from rfl,
        h00, h01, h02, h10, h11, h12, h20, h21, h22]
  let A₀ : Matrix (Fin 2) (Fin 2) ℝ := Matrix.of fun i j => A i.castSucc j
  let B₀ : Matrix (Fin 2) (Fin 2) ℝ := Matrix.of fun i j => B i j.castSucc
  have hA₀B₀ : A₀ * B₀ = !![(8 : ℝ), 2; 2, 5] := by
    ext i j
    have hij := congr_fun (congr_fun hAB i.castSucc) j.castSucc
    simp only [Matrix.mul_apply, Fin.sum_univ_two, A₀, B₀, Matrix.of_apply] at hij ⊢
    fin_cases i <;> fin_cases j <;> simpa [h00, h01, h10, h11] using hij
  have hdet_prod : A₀.det * B₀.det = 36 := by
    rw [← Matrix.det_mul, hA₀B₀, Matrix.det_fin_two]
    norm_num
  have hdetA : A₀.det ≠ 0 := by intro h; rw [h, zero_mul] at hdet_prod; norm_num at hdet_prod
  have hdetB : B₀.det ≠ 0 := by intro h; rw [h, mul_zero] at hdet_prod; norm_num at hdet_prod
  haveI : Invertible A₀ := Matrix.invertibleOfIsUnitDet A₀ (isUnit_iff_ne_zero.mpr hdetA)
  haveI : Invertible B₀ := Matrix.invertibleOfIsUnitDet B₀ (isUnit_iff_ne_zero.mpr hdetB)
  let M : Matrix (Fin 2) (Fin 2) ℝ := B * A - 9 * (1 : Matrix (Fin 2) (Fin 2) ℝ)
  have hAMB_big : A * M * B = 0 := by
    calc A * M * B = A * (B * A) * B - A * (9 * (1 : Matrix (Fin 2) (Fin 2) ℝ)) * B := by
            simp only [M, Matrix.mul_sub, Matrix.sub_mul]
      _ = (A * B) * (A * B) - (9 : ℝ) • (A * B) := by
            congr 1
            · simp only [Matrix.mul_assoc]
            · have h9 : (9 : Matrix (Fin 2) (Fin 2) ℝ) * 1 = (9 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ) := by
                ext i j
                simp only [mul_one, Matrix.smul_apply, smul_eq_mul, Matrix.one_apply,
                  Matrix.ofNat_apply]
                split_ifs <;> norm_num
              rw [h9, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one]
      _ = P * P - (9 : ℝ) • P := by rw [hAB]
      _ = 0 := by rw [hPsq, sub_self]
  have hAMB_sub : A₀ * M * B₀ = 0 := by
    ext i j
    have hij := congr_fun (congr_fun hAMB_big i.castSucc) j.castSucc
    simp only [Matrix.mul_apply, Matrix.zero_apply, A₀, B₀, Matrix.of_apply] at hij ⊢
    exact hij
  have hM0 : M = 0 := by
    calc M = ⅟A₀ * (A₀ * M * B₀) * ⅟B₀ := by simp [Matrix.mul_assoc]
      _ = ⅟A₀ * 0 * ⅟B₀ := by rw [hAMB_sub]
      _ = 0 := by simp
  exact sub_eq_zero.mp hM0
