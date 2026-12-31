import Mathlib

open Set Nat

theorem putnam_2007_b1 (f : Polynomial ℤ)
(hf : ∀ n : ℕ, f.coeff n ≥ 0)
(hfnconst : ∃ n : ℕ, n > 0 ∧ f.coeff n > 0)
(n : ℤ)
(hn : n > 0)
: f.eval n ∣ f.eval (f.eval n + 1) ↔ n = 1 := by
  -- The input f(n) + 1 is congruent to 1 modulo f(n).
  have hdiff : f.eval n ∣ f.eval (f.eval n + 1) - f.eval 1 := by
    simpa only [add_sub_cancel_right] using Polynomial.sub_dvd_eval_sub (f.eval n + 1) 1 f
  constructor
  · intro h
    have hdiv : f.eval n ∣ f.eval 1 := by
      simpa only [sub_sub_cancel] using dvd_sub h hdiff
    obtain ⟨k, hk, hc⟩ := hfnconst
    have hmem : k ∈ Finset.range (f.natDegree + 1) :=
      Finset.mem_range.mpr (Nat.lt_succ_of_le (Polynomial.le_natDegree_of_ne_zero hc.ne'))
    have hpos : 0 < f.eval 1 := by
      rw [Polynomial.eval_eq_sum_range]
      simp only [one_pow, mul_one]
      exact Finset.sum_pos' (fun i _ => hf i) ⟨k, hmem, hc⟩
    by_contra hne
    have hgt : 1 < n := by omega
    -- Each term is nondecreasing, and the term of degree k increases strictly.
    have hlt : f.eval 1 < f.eval n := by
      rw [Polynomial.eval_eq_sum_range, Polynomial.eval_eq_sum_range]
      refine Finset.sum_lt_sum (fun i _ => ?_) ⟨k, hmem, ?_⟩
      · rw [one_pow]
        exact mul_le_mul_of_nonneg_left (one_le_pow₀ hgt.le) (hf i)
      · rw [one_pow]
        exact mul_lt_mul_of_pos_left (one_lt_pow₀ hgt hk.ne') hc
    exact hlt.not_ge (Int.le_of_dvd hpos hdiv)
  · rintro rfl
    simpa only [sub_add_cancel] using dvd_add hdiff (dvd_refl (f.eval 1))
