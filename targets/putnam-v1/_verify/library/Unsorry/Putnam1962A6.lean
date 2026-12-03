import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Set.Defs

/-- Addition gives the positive integers; clearing denominators then fixes every rational sign. -/
theorem putnam_1962_a6 (S : Set ℚ)
    (hSadd : ∀ a ∈ S, ∀ b ∈ S, a + b ∈ S)
    (hSprod : ∀ a ∈ S, ∀ b ∈ S, a * b ∈ S)
    (hScond : ∀ r : ℚ, (r ∈ S ∨ -r ∈ S ∨ r = 0) ∧ ¬(r ∈ S ∧ -r ∈ S) ∧
      ¬(r ∈ S ∧ r = 0) ∧ ¬(-r ∈ S ∧ r = 0)) :
    S = { r : ℚ | r > 0 } := by
  have hone : (1 : ℚ) ∈ S := by
    rcases (hScond 1).1 with h | h | h
    · exact h
    · simpa using hSprod _ h _ h
    · exact (one_ne_zero h).elim
  have hnat (n : ℕ) (hn : 0 < n) : (n : ℚ) ∈ S := by
    obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
    clear hn
    induction k with
    | zero => simpa using hone
    | succ k ih => simpa only [Nat.cast_succ] using hSadd _ ih _ hone
  have hpos (r : ℚ) (hr : 0 < r) : r ∈ S := by
    rcases (hScond r).1 with h | h | h
    · exact h
    · have hnum : 0 < r.num := Rat.num_pos.mpr hr
      have heq : (r.num.toNat : ℚ) = (r.num : ℚ) := by
        exact_mod_cast Int.toNat_of_nonneg hnum.le
      have hnumS : (r.num : ℚ) ∈ S := heq ▸ hnat _ (by omega)
      have hneg := hSprod _ h _ (hnat _ r.pos)
      rw [neg_mul, Rat.mul_den_eq_num] at hneg
      exact ((hScond _).2.1 ⟨hnumS, hneg⟩).elim
    · exact (hr.ne' h).elim
  ext r
  change r ∈ S ↔ 0 < r
  refine ⟨fun hr => ?_, hpos r⟩
  rcases lt_trichotomy r 0 with h | h | h
  · exact ((hScond r).2.1 ⟨hr, hpos (-r) (neg_pos.mpr h)⟩).elim
  · exact ((hScond r).2.2.1 ⟨hr, h⟩).elim
  · exact h
