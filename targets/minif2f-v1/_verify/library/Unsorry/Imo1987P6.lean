import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1987_p6 (p : ℕ) (f : ℕ → ℕ) (h₀ : ∀ x, f x = x ^ 2 + x + p)
  (h₁ : ∀ k : ℕ, k ≤ Nat.floor (Real.sqrt (p / 3)) → Nat.Prime (f k)) :
   ∀ i ≤ p - 2, Nat.Prime (f i) := by
  have hp : Nat.Prime p := by
    have h0 := h₁ 0 (Nat.zero_le _)
    rw [h₀] at h0
    simpa using h0
  have hp2 : 2 ≤ p := hp.two_le
  intro i
  induction i using Nat.strong_induction_on with
  | h i ih =>
    intro hi
    by_contra hnp
    have hfi : f i = i ^ 2 + i + p := h₀ i
    have hi2 : i + 2 ≤ p := by omega
    have hfi_pos : 0 < f i := by omega
    have hfi_ne1 : f i ≠ 1 := by omega
    set q := (f i).minFac
    have hq_prime : Nat.Prime q := Nat.minFac_prime hfi_ne1
    have hq_dvd : q ∣ f i := Nat.minFac_dvd (f i)
    have hq_sq : q ^ 2 ≤ f i := Nat.minFac_sq_le_self hfi_pos hnp
    have hq_lt_p : q < p := by
      by_contra hge
      push_neg at hge
      nlinarith
    have hi_lt_q : i < q := by
      by_contra hle
      push_neg at hle
      set r := i - q
      have hir : i = r + q := by omega
      have hq2 : 2 ≤ q := hq_prime.two_le
      have hr_lt : r < i := by omega
      have hfr_prime : Nat.Prime (f r) := ih r hr_lt (by omega)
      have hrel : f i = f r + q * (2 * r + q + 1) := by
        rw [h₀ i, h₀ r, hir]
        ring
      have hq_dvd_fr : q ∣ f r :=
        (Nat.dvd_add_left (dvd_mul_right q (2 * r + q + 1))).mp (hrel ▸ hq_dvd)
      have hq_eq : q = f r := (Nat.prime_dvd_prime_iff_eq hq_prime hfr_prime).mp hq_dvd_fr
      have hfr_ge : p ≤ f r := by rw [h₀ r]; omega
      omega
    have h2i_le_q : 2 * i + 1 ≤ q := by
      by_contra hlt
      push_neg at hlt
      set j := q - i - 1
      have hjq : i + j + 1 = q := by omega
      have hj_lt : j < i := by omega
      have hfj_prime : Nat.Prime (f j) := ih j hj_lt (by omega)
      set d := i - j
      have hid : i = j + d := by omega
      have hrel : f i = f j + q * d := by
        rw [h₀ i, h₀ j, ← hjq, hid]
        ring
      have hq_dvd_fj : q ∣ f j :=
        (Nat.dvd_add_left (dvd_mul_right q d)).mp (hrel ▸ hq_dvd)
      have hq_eq : q = f j := (Nat.prime_dvd_prime_iff_eq hq_prime hfj_prime).mp hq_dvd_fj
      have hfj_ge : p ≤ f j := by rw [h₀ j]; omega
      omega
    have h3 : 3 * i ^ 2 + 3 * i + 1 ≤ p := by nlinarith
    have hi_le : i ≤ Nat.floor (Real.sqrt (p / 3)) := by
      rw [Nat.le_floor_iff (Real.sqrt_nonneg _)]
      apply Real.le_sqrt_of_sq_le
      have h3n : 3 * i ^ 2 ≤ p := by omega
      have h3r : (3 : ℝ) * (i : ℝ) ^ 2 ≤ (p : ℝ) := by exact_mod_cast h3n
      linarith
    exact hnp (h₁ i hi_le)
