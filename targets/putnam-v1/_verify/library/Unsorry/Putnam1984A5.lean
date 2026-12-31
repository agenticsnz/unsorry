import Mathlib

section

open MeasureTheory Set

private lemma beta84 (t : ℝ) (ht : 0 ≤ t) (a b : ℕ) :
    ∫ x in Icc 0 t, x ^ a * (t-x) ^ b =
      t^(a+b+1) * a.factorial * b.factorial / ((a+b+1).factorial : ℝ) := by
  induction b generalizing a with
  | zero =>
    simp only [pow_zero, mul_one, Nat.add_zero, integral_Icc_eq_integral_Ioc,
      ← intervalIntegral.integral_of_le ht, integral_pow, zero_pow (Nat.succ_ne_zero _),
      sub_zero, Nat.factorial_zero, Nat.cast_one, Nat.factorial_succ]
    push_cast
    field_simp
  | succ b ih =>
    have he (x : ℝ) : x ^ a * (t-x) ^ (b+1) =
        t * (x ^ a * (t-x) ^ b) - x ^ (a+1) * (t-x) ^ b := by ring
    simp_rw [he]
    rw [integral_sub, integral_const_mul, ih a, ih (a+1)]
    · rw [show a + 1 + b + 1 = a + b + 1 + 1 by omega,
        show a + (b+1) + 1 = a + b + 1 + 1 by omega,
        pow_succ t, Nat.factorial_succ (a + b + 1), Nat.factorial_succ b, Nat.factorial_succ a]
      push_cast
      field_simp
      ring
    · exact (show Continuous (fun x : ℝ => t * (x ^ a * (t-x) ^ b)) by fun_prop).integrableOn_Icc
    · exact (show Continuous (fun x : ℝ => x ^ (a+1) * (t-x) ^ b) by fun_prop).integrableOn_Icc

private def T84 (n : ℕ) (t : ℝ) : Set (Fin n → ℝ) :=
  {p | (∀ i, 0 ≤ p i) ∧ ∑ i, p i ≤ t}

private lemma compact84 (n : ℕ) (t : ℝ) : IsCompact (T84 n t) := by
  apply (isCompact_Icc (a := (0 : Fin n → ℝ)) (b := fun _ => t)).of_isClosed_subset
  · unfold T84
    simp only [setOf_and, setOf_forall]
    exact (isClosed_iInter (fun i => isClosed_le continuous_const (continuous_apply i))).inter
      (isClosed_le (by fun_prop) continuous_const)
  intro p hp
  exact ⟨hp.1, fun i => (Finset.single_le_sum (f := p) (fun j _ => hp.1 j)
    (Finset.mem_univ i)).trans hp.2⟩

private lemma slice84 {n : ℕ} (t : ℝ) (g : (Fin (n+1) → ℝ) → ℝ) (hg : Continuous g) :
    ∫ p in T84 (n+1) t, g p =
      ∫ x in Icc 0 t, ∫ q in T84 n (t-x), g (Fin.cons x q) := by
  have h := (volume_preserving_piFinSuccAbove (fun _ : Fin (n+1) => ℝ) 0).symm
  have hi := h.integrable_comp_of_integrable
    ((integrable_indicator_iff (compact84 (n+1) t).measurableSet).2
      (hg.continuousOn.integrableOn_compact (compact84 (n+1) t)))
  rw [← integral_indicator (compact84 (n+1) t).measurableSet,
    ← h.integral_comp', ← integral_indicator measurableSet_Icc]
  refine (integral_prod _ hi).trans ?_
  apply integral_congr_ae
  filter_upwards with x
  have hmem (q : Fin n → ℝ) : Fin.cons x q ∈ T84 (n+1) t ↔
      x ∈ Icc 0 t ∧ q ∈ T84 n (t-x) := by
    simp only [T84, mem_setOf_eq, Fin.forall_fin_succ, Fin.sum_univ_succ,
      Fin.cons_zero, Fin.cons_succ, mem_Icc]
    constructor
    · rintro ⟨⟨hx,hq⟩,hs⟩
      exact ⟨⟨hx, by linarith [Finset.sum_nonneg (s := Finset.univ) (fun i _ => hq i)]⟩,
        hq, by linarith⟩
    · rintro ⟨⟨hx,_⟩,hq,hs⟩
      exact ⟨⟨hx,hq⟩, by linarith⟩
  simp only [Function.comp_apply, MeasurableEquiv.piFinSuccAbove_symm_apply, Fin.insertNthEquiv, Fin.insertNth_zero,
    Equiv.coe_fn_mk, Fin.zero_succAbove, cast_eq]
  by_cases hx : x ∈ Icc 0 t
  · rw [indicator_of_mem hx, ← integral_indicator (compact84 n (t-x)).measurableSet]
    apply integral_congr_ae
    filter_upwards with q
    change (T84 (n+1) t).indicator g (Fin.cons x q) = _
    by_cases hq : q ∈ T84 n (t-x)
    · rw [indicator_of_mem ((hmem q).mpr ⟨hx,hq⟩), indicator_of_mem hq]
    · rw [indicator_of_notMem (fun hh => hq ((hmem q).mp hh).2), indicator_of_notMem hq]
  · simp [indicator, hmem, hx]

private lemma tri84 :
    ∫ p in T84 3 1, p 0 ^ 1 * p 1 ^ 9 * p 2 ^ 8 * (1 - p 0 - p 1 - p 2) ^ 4 =
      ((1 : ℕ).factorial * (9 : ℕ).factorial * (8 : ℕ).factorial * (4 : ℕ).factorial : ℝ) /
        (25 : ℕ).factorial := by
  have h₁ (x y : ℝ) (h : 0 ≤ 1 - x - y) :
      (∫ q in T84 1 (1-x-y), x ^ 1 * y ^ 9 * q 0 ^ 8 * (1-x-y-q 0)^4) =
        (x ^ 1 * y ^ 9) * ((1-x-y)^13 * (8 : ℕ).factorial * (4 : ℕ).factorial /
          (13 : ℕ).factorial) := by
    rw [slice84 _ _ (by fun_prop)]
    conv_rhs => rw [← beta84 (1-x-y) h 8 4, ← integral_const_mul]
    refine setIntegral_congr_fun measurableSet_Icc (fun z hz => ?_)
    have he : T84 0 (1-x-y-z) = univ := by
      ext p
      simp [T84, sub_nonneg.mpr hz.2]
    rw [he]
    have hv : volume.real (univ : Set (Fin 0 → ℝ)) = 1 := by
      change ((Measure.pi (fun _ : Fin 0 => (volume : Measure ℝ))) univ).toReal = 1
      simp
    simp [mul_assoc, hv]
  have h₂ (x : ℝ) (hx : 0 ≤ 1-x) :
      (∫ q in T84 2 (1-x), x ^ 1 * q 0 ^ 9 * q 1 ^ 8 * (1-x-q 0-q 1)^4) =
        x ^ 1 * (1-x)^23 * ((9 : ℕ).factorial * (8 : ℕ).factorial * (4 : ℕ).factorial /
          ((23 : ℕ).factorial : ℝ)) := by
    rw [slice84 _ _ (by fun_prop)]
    calc
      _ = (x ^ 1 * ((8 : ℕ).factorial * (4 : ℕ).factorial / ((13 : ℕ).factorial : ℝ))) *
            ∫ y in Icc 0 (1-x), y ^ 9 * (1-x-y)^13 := by
          rw [← integral_const_mul]
          refine setIntegral_congr_fun measurableSet_Icc (fun y hy => ?_)
          change (∫ q in T84 1 (1-x-y), x^1 * y^9 * q 0^8 * (1-x-y-q 0)^4) = _
          rw [h₁ x y (sub_nonneg.mpr hy.2)]
          ring
      _ = _ := by rw [beta84 _ hx]; norm_num [Nat.factorial]; ring
  rw [slice84 _ _ (by fun_prop)]
  calc
    _ = (∫ x in Icc (0:ℝ) 1, x ^ 1 * (1-x)^23) *
          ((9 : ℕ).factorial * (8 : ℕ).factorial * (4 : ℕ).factorial / ((23 : ℕ).factorial : ℝ)) := by
        rw [← integral_mul_const]
        exact setIntegral_congr_fun measurableSet_Icc (fun x hx => h₂ x (sub_nonneg.mpr hx.2))
    _ = _ := by rw [beta84 _ zero_le_one]; norm_num [Nat.factorial]

end

open Topology Filter Nat
abbrev putnam_1984_a5_solution : ℕ × ℕ × ℕ × ℕ × ℕ := (1, 9, 8, 4, 25)

theorem putnam_1984_a5 (R : Set (Fin 3 → ℝ))
    (w : (Fin 3 → ℝ) → ℝ)
    (hR : R = {p | (∀ i : Fin 3, p i ≥ 0) ∧ p 0 + p 1 + p 2 ≤ 1})
    (hw : ∀ p, w p = 1 - p 0 - p 1 - p 2) :
      let (a, b, c, d, n) := putnam_1984_a5_solution;
      a > 0 ∧ b > 0 ∧ c > 0 ∧ d > 0 ∧ n > 0 ∧
      (∫ p in R, (p 0) ^ 1 * (p 1) ^ 9 * (p 2) ^ 8 * (w p) ^ 4 = ((a)! * (b)! * (c)! * (d)! : ℝ) / (n)!) := by
  have he : R = T84 3 1 := by
    rw [hR]
    ext p
    simp only [T84, Set.mem_setOf_eq, Fin.sum_univ_three, ge_iff_le, add_assoc]
  rw [he, funext hw]
  exact ⟨by decide, by decide, by decide, by decide, by decide, tri84⟩
