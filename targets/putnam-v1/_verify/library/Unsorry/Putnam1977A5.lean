import Mathlib

open RingHom Set Nat

theorem putnam_1977_a5 (p m n : ℕ)
(hp : Nat.Prime p)
(hmgen : m ≥ n)
: (choose (p * m) (p * n) ≡ choose m n [MOD p]) := by
  letI : Fact p.Prime := ⟨hp⟩
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmgen
  simpa only [Nat.mul_mod_right, Nat.choose_zero_right, one_mul,
    Nat.mul_div_cancel_left _ hp.pos] using
    (Choose.choose_modEq_choose_mod_mul_choose_div_nat
      (p := p) (n := p * (n + d)) (k := p * n))
