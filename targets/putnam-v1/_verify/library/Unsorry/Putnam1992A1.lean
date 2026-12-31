import Mathlib

open Topology Filter

theorem putnam_1992_a1 (f : ℤ → ℤ) :
  (f = fun n ↦ 1 - n) ↔
  (∀ n : ℤ, f (f n) = n) ∧ (∀ n : ℤ, f (f (n + 2) + 2) = n) ∧ (f 0 = 1) := by
  constructor
  · rintro rfl
    refine ⟨fun n => ?_, fun n => ?_, ?_⟩ <;> ring
  · rintro ⟨hi, hs, h0⟩
    have step (k : ℤ) : f (k + 2) + 2 = f k := by
      exact (hi (f (k + 2) + 2)).symm.trans (congrArg f (hs k))
    have h1 := hi 0
    rw [h0] at h1
    have shift (r : ℤ) (hr : f r = 1 - r) (z : ℤ) :
        f (r + 2*z) = 1 - (r + 2*z) := by
      induction z using Int.induction_on with
      | zero => simpa using hr
      | succ n ih =>
        rw [show r + 2 * ((n : ℤ) + 1) = (r + 2*n) + 2 by ring]
        linarith [step (r + 2*n)]
      | pred n ih =>
        have h := step (r + 2 * (-(n : ℤ) - 1))
        rw [show r + 2 * (-(n : ℤ) - 1) + 2 = r + 2 * (-(n : ℤ)) by ring] at h
        linarith
    funext n
    rcases Int.even_or_odd n with ⟨z, hz⟩ | ⟨z, hz⟩
    · rw [show n = 0 + 2*z by omega]
      exact shift 0 (by simpa using h0) z
    · rw [show n = 1 + 2*z by omega]
      exact shift 1 (by simpa using h1) z
