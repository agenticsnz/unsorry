import Mathlib

open Set MvPolynomial

theorem putnam_1971_b1 (S : Type*) [Mul S]
(hself : ∀ x : S, x * x = x)
(h2 : ∀ x y z : S, (x * y) * z = (y * z) * x)
: (∀ x y z : S, (x * y) * z = x * (y * z)) ∧ (∀ x y : S, x * y = y * x) := by
  have first (x y : S) : (x * y) * x = x * y := by
    rw [← h2 x x y, hself]
  have second (x y : S) : (x * y) * y = y * x := by
    rw [h2 x y y, hself]
  have absorb (x y : S) : x * (x * y) = x * y := by
    have h := h2 (x * y) x x
    rw [first, first, hself] at h
    exact h.symm
  have comm (x y : S) : x * y = y * x := by
    calc
      x * y = (y * (y * x)) * x := by rw [absorb, second]
      _ = (x * y) * (y * x) := (h2 x y (y * x)).symm
      _ = ((y * x) * x) * y := (h2 (y * x) x y).symm
      _ = y * x := by rw [second, second]
  exact ⟨fun x y z => (h2 x y z).trans (comm (y * z) x), comm⟩
