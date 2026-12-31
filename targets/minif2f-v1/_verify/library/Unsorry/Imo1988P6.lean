import Mathlib

open BigOperators Real Nat Topology Rat

-- Replace the larger coordinate b by the other root c = a*k - b.
private lemma squareOfOrderedSolution (k : ℕ) (hk : 0 < k) (a b : ℕ)
    (hab : a ≤ b) (h : a ^ 2 + b ^ 2 = (a * b + 1) * k) :
    ∃ x : ℕ, x ^ 2 = k := by
  induction a using Nat.strong_induction_on generalizing b with
  | h a ih =>
    by_cases ha : a = 0
    · subst a
      exact ⟨b, by simpa using h⟩
    have hle : b ≤ a * k := by
      by_contra! hb
      have hk' : k ≤ a * k := Nat.le_mul_of_pos_left k (by omega)
      have hm := Nat.mul_le_mul_left b (show a * k + 1 ≤ b from hb)
      nlinarith
    let c := a * k - b
    have hsum : b + c = a * k := Nat.add_sub_of_le hle
    have hprod : b * c + k = a ^ 2 := by
      have hm : b * (b + c) = b * (a * k) := congrArg (b * ·) hsum
      linarith only [hm, h]
    have hlt : c < a := by
      by_contra! hca
      have hm := Nat.mul_le_mul hab hca
      linarith only [hm, hprod, hk]
    apply ih c hlt a hlt.le
    calc
      c ^ 2 + a ^ 2 = c * (b + c) + k := by rw [← hprod]; ring
      _ = (c * a + 1) * k := by rw [hsum]; ring

theorem imo_1988_p6 (a b : ℕ) (h₀ : 0 < a ∧ 0 < b) (h₁ : a * b + 1 ∣ a ^ 2 + b ^ 2) :
  ∃ x : ℕ, (x ^ 2 : ℝ) = (a ^ 2 + b ^ 2) / (a * b + 1) := by
  obtain ⟨k, he⟩ := h₁
  have hk : 0 < k := by
    obtain ⟨ha, hb⟩ := h₀
    by_contra! hz
    have hk0 : k = 0 := by omega
    rw [hk0, mul_zero] at he
    exact (by positivity : 0 < a ^ 2 + b ^ 2).ne' he
  have sq : ∃ x : ℕ, x ^ 2 = k := by
    rcases le_total a b with hab | hba
    · exact squareOfOrderedSolution k hk a b hab he
    · apply squareOfOrderedSolution k hk b a hba
      rw [add_comm (b ^ 2), mul_comm b a]
      exact he
  obtain ⟨x, hx⟩ := sq
  refine ⟨x, ?_⟩
  apply (eq_div_iff (by positivity)).mpr
  rw [← hx] at he
  rw [mul_comm]
  exact_mod_cast he.symm
