import Mathlib

open Set Topology Filter Polynomial MeasureTheory

theorem putnam_1979_b6 (n : ℕ)
(z : Fin n → ℂ)
: (|((∑ i : Fin n, (z i) ^ 2) ^ ((1 : ℂ) / 2)).re| ≤ ∑ i : Fin n, |(z i).re|) := by
  let s := ∑ i : Fin n, (z i) ^ 2
  let w := s ^ ((1 : ℂ) / 2)
  have hw : w ^ 2 = s := by
    dsimp only [w]
    rw [← Complex.cpow_mul_ofNat, div_mul_cancel₀ _ (by norm_num : (2 : ℂ) ≠ 0),
      Complex.cpow_one]
  have hsq (a : ℂ) : 2 * a.re ^ 2 = ‖a ^ 2‖ + (a ^ 2).re := by
    rw [norm_pow, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply, sq a, Complex.mul_re]
    ring
  have h : 2 * w.re ^ 2 ≤ 2 * ∑ i : Fin n, (z i).re ^ 2 := by
    calc
      _ = ‖s‖ + s.re := by rw [hsq w, hw]
      _ ≤ (∑ i : Fin n, ‖(z i) ^ 2‖) + s.re := add_le_add_left (norm_sum_le _ _) _
      _ = 2 * ∑ i : Fin n, (z i).re ^ 2 := by
        dsimp only [s]
        rw [Complex.re_sum, ← Finset.sum_add_distrib, Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => (hsq (z i)).symm
  change |w.re| ≤ _
  apply le_of_sq_le_sq _ (Finset.sum_nonneg fun i _ => abs_nonneg _)
  rw [sq_abs]
  calc
    _ ≤ ∑ i : Fin n, (z i).re ^ 2 := by linarith
    _ ≤ (∑ i : Fin n, |(z i).re|) ^ 2 := by
      simpa only [sq_abs] using
        (Finset.sum_sq_le_sq_sum_of_nonneg (s := Finset.univ)
          (f := fun i => |(z i).re|) (fun i _ => abs_nonneg _))
