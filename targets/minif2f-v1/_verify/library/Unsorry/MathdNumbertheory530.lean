import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_530 (n k : ℕ) (h₀ : 0 < n ∧ 0 < k) (h₀ : (n : ℝ) / k < 6)
  (h₁ : (5 : ℝ) < n / k) : 22 ≤ Nat.lcm n k / Nat.gcd n k := by
  rename_i hp
  have hk : 0 < (k : ℝ) := by exact_mod_cast hp.2
  have ha : 5 * k < n := by exact_mod_cast (lt_div_iff₀ hk).mp h₁
  have hb : n < 6 * k := by exact_mod_cast (div_lt_iff₀ hk).mp h₀
  obtain ⟨a,he⟩ := Nat.gcd_dvd_left n k
  obtain ⟨b,hf⟩ := Nat.gcd_dvd_right n k
  have hm := Nat.gcd_mul_lcm n k
  have hg := Nat.gcd_pos_of_pos_right n hp.2
  set g := Nat.gcd n k
  have hx : 5 * b < a := by
    apply Nat.lt_of_mul_lt_mul_left (a := g)
    rw [← he, mul_left_comm, ← hf]
    exact ha
  have hy : a < 6 * b := by
    apply Nat.lt_of_mul_lt_mul_left (a := g)
    rw [← he, mul_left_comm, ← hf]
    exact hb
  have h : 22 ≤ a * b := by
    have hu : 2 ≤ b := by omega
    have hv : 11 ≤ a := by omega
    exact Nat.mul_le_mul hv hu
  rw [Nat.le_div_iff_mul_le hg]
  apply le_of_mul_le_mul_left _ hg
  calc
    g * (22 * g) = g * g * 22 := by ring
    _ ≤ g * g * (a * b) := Nat.mul_le_mul_left _ h
    _ = n * k := by calc
      _ = (g * a) * (g * b) := by ring
      _ = n * k := congrArg₂ (· * ·) he.symm hf.symm
    _ = g * Nat.lcm n k := hm.symm
