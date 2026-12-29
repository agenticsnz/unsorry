import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_155 :
  Finset.card (Finset.filter (fun x => x % 19 = 7) (Finset.Icc 100 999)) = 48 := by
  have hc : (Finset.Icc (5 : ℕ) 52).card = 48 := by
    rw [Nat.card_Icc]
  rw [← hc]
  apply Finset.card_bij (fun x _ => x / 19)
  · intro x hx
    simp only [Finset.mem_filter, Finset.mem_Icc] at hx ⊢
    omega
  · intro x hx y hy he
    simp only [Finset.mem_filter, Finset.mem_Icc] at hx hy
    omega
  · intro k hk
    rw [Finset.mem_Icc] at hk
    refine ⟨19 * k + 7, ?_, ?_⟩
    · simp only [Finset.mem_filter, Finset.mem_Icc]
      omega
    · omega
