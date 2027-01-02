import Mathlib

open EuclideanGeometry Filter Topology Set

theorem putnam_1972_a2 : (∀ (S : Type*) (_ : Mul S), (∀ x y : S, x * (x * y) = y ∧ ((y * x) * x) = y) → (∀ x y : S, x * y = y * x)) ∧ ∃ (S : Type*) (_ : Mul S), (∀ x y : S, x * (x * y) = y ∧ ((y * x) * x) = y) ∧ ¬(∀ x y z : S, x * (y * z) = (x * y) * z) := by
  constructor
  · intro S inst h x y
    have hy : y * (x * y) = x := by
      calc
        y * (x * y) = (x * (x * y)) * (x * y) := by rw [(h x y).1]
        _ = x := (h (x * y) x).2
    exact ((h y (x * y)).1).symm.trans (congrArg (y * ·) hy)
  · -- The operation taking the negative of a sum is not associative.
    refine ⟨ULift ℤ, ⟨fun x y => ⟨-x.down - y.down⟩⟩, ?_, ?_⟩
    · intro x y
      constructor
      · apply ULift.ext
        change -x.down - (-x.down - y.down) = y.down
        ring
      · apply ULift.ext
        change -(-y.down - x.down) - x.down = y.down
        ring
    · intro h
      have bad : (-1 : ℤ) - (-0 - 0) = -(-1 - 0) - 0 :=
        congrArg ULift.down (h ⟨1⟩ ⟨0⟩ ⟨0⟩)
      norm_num at bad
