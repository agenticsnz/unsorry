import Mathlib

open Topology Filter

theorem putnam_2001_a1 (S : Type*)
[Mul S]
(hS : ∀ a b : S, (a * b) * a = b)
: ∀ a b : S, a * (b * a) = b := by
  intro a b
  have h := hS (b * a) b
  rw [hS b a] at h
  exact h
