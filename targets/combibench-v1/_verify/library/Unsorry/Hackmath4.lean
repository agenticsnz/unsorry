import Mathlib

theorem hackmath_4 : IsLeast {n | ∀ f : Fin n → Fin 12, ∃ a b, a ≠ b ∧ f a = f b} ((13) : ℕ ) := by
  constructor
  · intro f
    exact Fintype.exists_ne_map_eq_of_card_lt f (by simp)
  · intro n hn
    by_contra! h
    have hl : n ≤ 12 := Nat.le_of_lt_succ h
    obtain ⟨a,b,hab,he⟩ := hn (Fin.castLE hl)
    exact hab (Fin.castLE_injective hl he)
