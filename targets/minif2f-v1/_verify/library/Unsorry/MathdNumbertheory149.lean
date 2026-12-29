import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_149 :
  (∑ k ∈ Finset.filter (fun x => x % 8 = 5 ∧ x % 6 = 3) (Finset.range 50), k) = 66 := by
  have hs : Finset.filter (fun x => x % 8 = 5 ∧ x % 6 = 3) (Finset.range 50) =
      {21, 45} := by
    ext x
    simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_insert, Finset.mem_singleton]
    omega
  rw [hs]
  norm_num
