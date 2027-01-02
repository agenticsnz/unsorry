import Mathlib

abbrev putnam_1998_a4_solution : Set ℕ := {n | n ≡ 1 [MOD 6]}

theorem putnam_1998_a4 (A : ℕ → List ℕ)
    (hA1 : A 1 = [0])
    (hA2 : A 2 = [1])
    (hA : ∀ n > 0, A (n + 2) = A (n + 1) ++ A n) :
    {n | 1 ≤ n ∧ 11 ∣ Nat.ofDigits 10 (A n).reverse} = putnam_1998_a4_solution := by
  -- Track the decimal shift and the value, both modulo 11.
  let state (n : ℕ) := (10 ^ (A n).length % 11, Nat.ofDigits 10 (A n).reverse % 11)
  let step (x y : ℕ × ℕ) := (y.1 * x.1 % 11, (x.2 + x.1 * y.2) % 11)
  have recA (n : ℕ) (hn : 0 < n) : state (n+2) = step (state n) (state (n+1)) := by
    simp only [state, step, hA n hn, List.length_append, List.reverse_append,
      Nat.ofDigits_append, List.length_reverse, pow_add]
    congr 1
    · exact Nat.mul_mod _ _ _
    · rw [Nat.add_mod, Nat.mul_mod, Nat.add_mod_mod]
  let table : ℕ → ℕ × ℕ := fun i =>
    match i with
    | 0 => (1,1)
    | 1 => (10,0)
    | 2 => (10,1)
    | 3 => (1,10)
    | 4 => (10,2)
    | _ => (10,1)
  have recT (n : ℕ) :
      table ((n+2)%6) = step (table (n%6)) (table ((n+1)%6)) := by
    rw [← Nat.mod_add_mod n 6 2, ← Nat.mod_add_mod n 6 1]
    have h := Nat.mod_lt n (by decide : 0 < 6)
    generalize n % 6 = r at *
    interval_cases r <;> decide
  have eq (n : ℕ) (hn : 0 < n) : state n = table (n%6) := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      match n with
      | 0 => omega
      | 1 => simp [state, hA1, table]
      | 2 => simp [state, hA2, table]
      | n+2+1 =>
        rw [show n+2+1 = n+1+2 by omega, recA (n+1) (by omega),
          ih (n+1) (by omega) (by omega), ih (n+1+1) (by omega) (by omega), ← recT]
  ext n
  change 1 ≤ n ∧ 11 ∣ Nat.ofDigits 10 (A n).reverse ↔ n % 6 = 1 % 6
  by_cases hn : 0 < n
  · rw [and_iff_right (show 1 ≤ n from hn), Nat.dvd_iff_mod_eq_zero]
    change (state n).2 = 0 ↔ _
    rw [eq n hn]
    have h := Nat.mod_lt n (by decide : 0 < 6)
    generalize n % 6 = r at *
    interval_cases r <;> decide
  · have : n = 0 := by omega
    simp [this]
