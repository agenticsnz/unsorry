import Mathlib

section

open scoped Classical

open Polynomial

private noncomputable def quartic (m : ℤ) : ℤ[X] :=
  X ^ 4 - C (2 * m + 4) * X ^ 2 + C ((m - 2) ^ 2)

private def goodBase (m : ℤ) : Prop := ∃ k : ℤ, k ^ 2 = m ∨ 2 * k ^ 2 = m

private lemma halfSquare {z m : ℤ} (h : z ^ 2 = 4 * m) : ∃ k : ℤ, k ^ 2 = m := by
  have he : Even (z ^ 2) := ⟨2 * m, by linarith⟩
  obtain ⟨k, hk⟩ := (Int.even_pow.mp he).1
  rw [hk] at h
  exact ⟨k, by linarith⟩

private lemma twiceSquare {z m : ℤ} (h : z ^ 2 = 8 * m) : goodBase m := by
  obtain ⟨j, hj⟩ := halfSquare (z := z) (m := 2 * m) (by linarith)
  have he : Even (j ^ 2) := ⟨m, by linarith⟩
  obtain ⟨k, hk⟩ := (Int.even_pow.mp he).1
  rw [hk] at hj
  exact ⟨k, Or.inr (by linarith)⟩

private lemma quadraticSystem {m u v w : ℤ}
    (h0 : v * w = (m - 2) ^ 2) (h1 : u * (w - v) = 0)
    (h2 : v + w - u ^ 2 = -(2 * m + 4)) : goodBase m := by
  rcases mul_eq_zero.mp h1 with hu | he
  · subst u
    apply twiceSquare (z := v + m + 2)
    linear_combination -h0 + v * h2
  · have hw := sub_eq_zero.mp he
    subst w
    have hp : (v - (m - 2)) * (v + (m - 2)) = 0 := by linarith
    rcases mul_eq_zero.mp hp with hv | hv
    · obtain ⟨k, hk⟩ := halfSquare (z := u) (m := m) (by linarith)
      exact ⟨k, Or.inl hk⟩
    · have hsq : u ^ 2 = 8 := by linarith
      have hu : -3 < u ∧ u < 3 := by constructor <;> nlinarith
      obtain ⟨hl, hr⟩ := hu
      interval_cases u <;> norm_num at hsq

private lemma quarticFacts (m : ℤ) : (quartic m).natDegree = 4 ∧ (quartic m).Monic := by
  unfold quartic
  constructor
  · compute_degree!
  · rw [show ∀ x y z : ℤ[X], x - y + z = x - (y - z) by intros; ring]
    exact monic_X_pow_sub (by compute_degree!)

private lemma linearCase {a b : ℤ[X]} {m : ℤ} (ha : a.Monic) (hda : a.natDegree = 1)
    (h : quartic m = a * b) : goodBase m := by
  let z := -a.coeff 0
  have hz : a.eval z = 0 := by
    have ht := a.as_sum_range_C_mul_X_pow
    have hc := ha.coeff_natDegree
    rw [hda] at ht hc
    conv_lhs => rw [ht]
    simp [Finset.sum_range_succ, hc, z]
  have he := congrArg (Polynomial.eval z) h
  simp only [quartic, eval_add, eval_sub, eval_mul, eval_C, eval_pow, eval_X, hz,
    zero_mul] at he
  apply twiceSquare (z := m + 2 - z ^ 2)
  linarith

private lemma quadraticCase {a b : ℤ[X]} {m : ℤ} (ha : a.Monic) (hb : b.Monic)
    (hda : a.natDegree = 2) (hdb : b.natDegree = 2) (h : quartic m = a * b) :
    goodBase m := by
  have ha2 := ha.coeff_natDegree
  have hb2 := hb.coeff_natDegree
  rw [hda] at ha2
  rw [hdb] at hb2
  have ha3 : a.coeff 3 = 0 := coeff_eq_zero_of_natDegree_lt (by omega)
  have hb3 : b.coeff 3 = 0 := coeff_eq_zero_of_natDegree_lt (by omega)
  have h0 := congrArg (fun p : ℤ[X] => p.coeff 0) h
  have h1 := congrArg (fun p : ℤ[X] => p.coeff 1) h
  have h2 := congrArg (fun p : ℤ[X] => p.coeff 2) h
  have h3 := congrArg (fun p : ℤ[X] => p.coeff 3) h
  simp only [quartic, coeff_add, coeff_sub, coeff_C_mul, coeff_X_pow, coeff_C] at h0 h1 h2 h3
  norm_num [coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk, Finset.sum_range_succ,
    ha2, hb2, ha3, hb3] at h0 h1 h2 h3
  have hneg : b.coeff 1 = -a.coeff 1 := by linarith
  rw [hneg] at h1 h2
  exact quadraticSystem (u := a.coeff 1) (v := a.coeff 0) (w := b.coeff 0)
    (by linarith) (by linarith) (by linarith)

private lemma fromFactors {a b : ℤ[X]} {m : ℤ}
    (ha : 1 ≤ a.natDegree) (hb : 1 ≤ b.natDegree) (h : quartic m = a * b) :
    goodBase m := by
  obtain ⟨hd, hm⟩ := quarticFacts m
  rw [h] at hd hm
  have ha0 : a ≠ 0 := (mul_ne_zero_iff.mp hm.ne_zero).1
  have hb0 : b ≠ 0 := (mul_ne_zero_iff.mp hm.ne_zero).2
  rw [natDegree_mul ha0 hb0] at hd
  have hc : a.leadingCoeff * b.leadingCoeff = 1 := by
    rw [← leadingCoeff_mul]
    exact hm
  let A := C b.leadingCoeff * a
  let B := C a.leadingCoeff * b
  have hA : A.Monic := by
    unfold A Monic
    rw [leadingCoeff_mul, leadingCoeff_C, mul_comm, hc]
  have hB : B.Monic := by
    unfold B Monic
    rw [leadingCoeff_mul, leadingCoeff_C, hc]
  have hAn : A.natDegree = a.natDegree := natDegree_C_mul (leadingCoeff_ne_zero.mpr hb0)
  have hBn : B.natDegree = b.natDegree := natDegree_C_mul (leadingCoeff_ne_zero.mpr ha0)
  have he : quartic m = A * B := by
    calc
      _ = C (a.leadingCoeff * b.leadingCoeff) * (a * b) := by rw [hc, map_one, one_mul, h]
      _ = _ := by unfold A B; rw [map_mul]; ring
  by_cases h1 : A.natDegree = 1
  · exact linearCase hA h1 he
  by_cases h2 : B.natDegree = 1
  · rw [mul_comm] at he
    exact linearCase hB h2 he
  exact quadraticCase hA hB (by omega) (by omega) he

end

open Topology Filter Polynomial Set
abbrev putnam_2001_a3_solution : Set ℤ := {m : ℤ | ∃ k : ℤ, k^2 = m ∨ 2*k^2 = m}

theorem putnam_2001_a3 (P : ℤ → Polynomial ℤ)
(hP : P = fun m : ℤ => (Polynomial.X)^4 - (Polynomial.C (2*m + 4))*(Polynomial.X)^2 + Polynomial.C ((m - 2)^2))
: {m : ℤ | ∃ a b, P m = a * b ∧
(∃ n ∈ Ici 1, a.coeff n ≠ 0) ∧ (∃ n ∈ Ici 1, b.coeff n ≠ 0)} = putnam_2001_a3_solution := by
  subst P
  ext m
  constructor
  · rintro ⟨a, b, h, ⟨i, hi, hai⟩, ⟨j, hj, hbj⟩⟩
    exact fromFactors (le_trans hi (le_natDegree_of_ne_zero hai))
      (le_trans hj (le_natDegree_of_ne_zero hbj)) h
  · rintro ⟨k, rfl | rfl⟩
    · refine ⟨X ^ 2 + C (2 * k) * X + C (k ^ 2 - 2),
        X ^ 2 - C (2 * k) * X + C (k ^ 2 - 2), ?_, ⟨2, by decide, ?_⟩, ⟨2, by decide, ?_⟩⟩
      · simp only [map_mul, map_pow, map_add, map_sub, map_ofNat]
        ring
      · simp only [coeff_add, coeff_C_mul, coeff_X, coeff_X_pow, coeff_C]
        norm_num
      · simp only [coeff_add, coeff_sub, coeff_C_mul, coeff_X, coeff_X_pow, coeff_C]
        norm_num
    · refine ⟨X ^ 2 + C (4 * k - 2 * k ^ 2 - 2),
        X ^ 2 + C (-4 * k - 2 * k ^ 2 - 2), ?_, ⟨2, by decide, ?_⟩, ⟨2, by decide, ?_⟩⟩
      · simp only [map_mul, map_pow, map_neg, map_add, map_sub, map_ofNat]
        ring
      · simp only [coeff_add, coeff_C, coeff_X_pow]
        norm_num
      · simp only [coeff_add, coeff_C, coeff_X_pow]
        norm_num
