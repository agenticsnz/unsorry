import Mathlib

open Topology Filter

theorem putnam_2000_a6 (f : Polynomial ℤ)
(a : ℕ → ℤ)
(ha0 : a 0 = 0)
(ha : ∀ n : ℕ, a (n + 1) = f.eval (a n))
: ((∃ m > 0, a m = 0) → (a 1 = 0 ∨ a 2 = 0)) := by
  rintro ⟨m, hm, hret⟩
  have per (i : ℕ) : a (i + m) = a i := by
    induction i with
    | zero => simpa [ha0] using hret
    | succ i ih => rw [Nat.succ_add, ha, ih, ha i]
  have forward (i j k : ℕ) : a i - a j ∣ a (i+k) - a (j+k) := by
    induction k with
    | zero => exact dvd_refl _
    | succ k ih =>
      rw [← Nat.add_assoc, ← Nat.add_assoc j, ha, ha (j+k)]
      exact ih.trans (Polynomial.sub_dvd_eval_sub _ _ f)
  have back (i j : ℕ) : a (i+1) - a (j+1) ∣ a i - a j := by
    have h := forward (i+1) (j+1) (m-1)
    rwa [show i+1+(m-1) = i+m by omega, show j+1+(m-1) = j+m by omega,
      per, per] at h
  by_cases h2 : a 2 = 0
  · exact Or.inr h2
  have distinct (i : ℕ) : a (i+2) ≠ a i := by
    induction i with
    | zero => simpa [ha0] using h2
    | succ i ih =>
      intro he
      have h := back (i+2) i
      rw [show a (i+2+1) = a (i+1) from he, sub_self, zero_dvd_iff, sub_eq_zero] at h
      exact ih h
  have step (i : ℕ) : a (i+2) - a (i+1) = a (i+1) - a i := by
    have h := Nat.dvd_antisymm (Int.natAbs_dvd_natAbs.mpr (back (i+1) i))
      (Int.natAbs_dvd_natAbs.mpr (forward (i+1) i 1))
    rcases Int.natAbs_eq_natAbs_iff.mp h with h | h
    · exact h
    · change a (i+2) - a (i+1) = -(a (i+1) - a i) at h
      rw [neg_sub] at h
      exact (distinct i (by linarith only [h])).elim
  have linear (i : ℕ) : a i = (i : ℤ) * a 1 ∧ a (i+1) - a i = a 1 := by
    induction i with
    | zero => simp [ha0]
    | succ i ih =>
      refine ⟨?_, (step i).trans ih.2⟩
      rw [Nat.cast_succ, add_mul, one_mul, ← ih.1]
      exact (sub_eq_iff_eq_add'.mp ih.2)
  left
  exact (mul_eq_zero.mp ((linear m).1.symm.trans hret)).resolve_left (by omega)
