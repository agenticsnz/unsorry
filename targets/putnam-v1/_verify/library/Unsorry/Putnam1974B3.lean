import Mathlib

open Set Nat Polynomial Filter Topology

theorem putnam_1974_b3 (α : ℝ)
(ha : Real.cos (Real.pi * α) = (1 : ℝ)/3)
: Irrational α := by
  rintro ⟨q, rfl⟩
  have h := niven (θ := Real.pi * (q : ℝ)) ⟨q, mul_comm _ _⟩
    ⟨1 / 3, by push_cast; exact ha⟩
  rw [ha] at h
  norm_num at h
