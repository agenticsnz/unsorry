import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Ring.Int.Parity
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Order.Interval.Set.Defs
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Zify

theorem putnam_1973_b3 (p : ℕ)
(pgt1 : p > 1)
(hprime : ∀ x ∈ Set.Ico 0 p, Nat.Prime (x^2 - x + p))
: ∃! triple : ℤ × ℤ × ℤ, let (a,b,c) := triple; b^2 - 4*a*c = 1 - 4*p ∧ 0 < a ∧ a ≤ c ∧ -a ≤ b ∧ b < a := by
  refine ⟨(1, -1, p), ?_, ?_⟩
  · dsimp
    exact ⟨rfl, by decide, by omega, by decide, by decide⟩
  rintro ⟨a, b, c⟩ ⟨hd, ha, hac, hlo, hhi⟩
  -- Reduction gives 3a² ≤ 4p - 1, so a < p.
  have hb : |b| ≤ a := abs_le.mpr ⟨hlo, hhi.le⟩
  have hb2 : |b| ^ 2 = 4 * (a * c - p) + 1 := by rw [sq_abs]; nlinarith
  have hap : a < p := by
    have hbound : 3 * a ^ 2 ≤ 4 * (p : ℤ) - 1 := by
      nlinarith [mul_self_le_mul_self (abs_nonneg b) hb, mul_le_mul_of_nonneg_left hac ha.le]
    by_contra! h
    have h2 : 2 ≤ a := by omega
    nlinarith [mul_le_mul_of_nonneg_left h2 ha.le]
  -- The odd discriminant lets us write |b| = 2x - 1 and ac = x² - x + p.
  obtain ⟨k, hk | hk⟩ := Int.even_or_odd' |b|
  · rw [hk] at hb2
    have : 4 * (k ^ 2 - a * c + p) = 1 := by linarith
    omega
  let x := (k + 1).toNat
  have hx : (x : ℤ) = k + 1 := by
    dsimp [x]
    have := abs_nonneg b
    omega
  have hp := hprime x ⟨Nat.zero_le _, by omega⟩
  have he : x ^ 2 - x + p = a.toNat * c.toNat := by
    zify [show x ≤ x ^ 2 by nlinarith]
    rw [Int.toNat_of_nonneg ha.le, Int.toNat_of_nonneg (ha.le.trans hac), hx]
    rw [hk] at hb2
    linarith
  rw [he] at hp
  have ha1 : a = 1 := by
    rcases Nat.prime_mul_iff.mp hp with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
  have hb1 : b = -1 := by
    rcases le_or_gt 0 b with h | h
    · rw [abs_of_nonneg h] at hk
      omega
    · omega
  subst a b
  have hc : c = p := by linarith
  exact congrArg (fun t : ℤ => (1, -1, t)) hc
