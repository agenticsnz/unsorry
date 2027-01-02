import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_211 :
  Finset.card (Finset.filter (fun n => 6 ∣ 4 * ↑n - (2 : ℤ)) (Finset.range 60)) = 20 := by
  rw [← Finset.card_range 20]
  apply Finset.card_bij (fun n _ => n / 3)
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_range] at hn ⊢
    omega
  · intro m hm n hn he
    simp only [Finset.mem_filter, Finset.mem_range] at hm hn
    omega
  · intro k hk
    rw [Finset.mem_range] at hk
    refine ⟨3 * k + 2, ?_, ?_⟩
    · simp only [Finset.mem_filter, Finset.mem_range]
      omega
    · omega
