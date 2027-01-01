import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-- The only pair with eventually constant gcd is (1, 1). -/
def Imo2024p2.answer : Set (ℕ × ℕ) := {(1, 1)}

export Imo2024p2 (answer)

-- At an exponent one short of a period modulo ab + 1, both sums vanish.
private theorem before_period {a b m n : ℕ} (hm : m = a * b + 1)
    (h : a ^ (n + 1) ≡ 1 [MOD m]) : m ∣ a ^ n + b := by
  have hc : Nat.Coprime a m := by simp [hm]
  apply hc.symm.dvd_of_dvd_mul_left
  rw [mul_add, ← pow_succ']
  apply ((h.add_right (a * b)).dvd_iff (dvd_refl m)).mpr
  rw [add_comm, ← hm]

theorem imo2024p2 : {(a, b) | 0 < a ∧ 0 < b ∧ ∃ g N : ℕ, 0 < g ∧ 0 < N ∧ ∀ n : ℕ, N ≤ n →
    Nat.gcd (a ^ n + b) (b ^ n + a) = g} = answer := by
  ext ⟨a, b⟩
  constructor
  · rintro ⟨ha, hb, g, N, _, _, hg⟩
    let m := a * b + 1
    let n := m.totient * (N + 1) - 1
    have hφ : 1 ≤ m.totient := Nat.totient_pos.mpr (Nat.succ_pos _)
    have hbig := Nat.mul_le_mul_right (N + 1) hφ
    rw [one_mul] at hbig
    have hn : N ≤ n := by dsimp [n]; omega
    have hperiod (x : ℕ) (hx : Nat.Coprime x m) : x ^ (n + 1) ≡ 1 [MOD m] := by
      rw [show n + 1 = m.totient * (N + 1) by dsimp [n]; omega, pow_mul]
      simpa only [one_pow] using (Nat.ModEq.pow_totient hx).pow (N + 1)
    have hpa := hperiod a (by simp [m])
    have hpb := hperiod b (by simp [m])
    have hmg : m ∣ g := by
      rw [← hg n hn]
      exact Nat.dvd_gcd (before_period rfl hpa) (before_period (by simp [m, mul_comm]) hpb)
    -- One step later the same divisor must divide 1 + b and 1 + a.
    rw [← hg (n + 1) (by omega)] at hmg
    have hmb : m ∣ 1 + b :=
      ((hpa.add_right b).dvd_iff (dvd_refl m)).mp (hmg.trans (Nat.gcd_dvd_left _ _))
    have hma : m ∣ 1 + a :=
      ((hpb.add_right a).dvd_iff (dvd_refl m)).mp (hmg.trans (Nat.gcd_dvd_right _ _))
    have hab := Nat.le_of_dvd (by omega : 0 < 1 + b) hmb
    have hba := Nat.le_of_dvd (by omega : 0 < 1 + a) hma
    dsimp [m] at hab hba
    have ha1 : a = 1 := by nlinarith
    have hb1 : b = 1 := by nlinarith
    exact Prod.ext ha1 hb1
  · intro hp
    change (a, b) = (1, 1) at hp
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hp
    exact ⟨by decide, by decide, 2, 1, by decide, by decide, fun n _ => by simp⟩
