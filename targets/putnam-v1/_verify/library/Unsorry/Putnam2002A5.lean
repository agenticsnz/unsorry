import Mathlib

open Nat Set

theorem putnam_2002_a5 (a : ℕ → ℚ)
(ha : a 0 = 1 ∧ ∀ n : ℕ, a (2*n + 1) = a n ∧ a (2*n + 2) = a n + a (n + 1))
: ∀ q : ℚ, q > 0 → q ∈ {a (n - 1) / a n | n ∈ Ici 1} := by
  have pairs (m n : ℕ) (hm : 0 < m) (hn : 0 < n) :
      ∃ k : ℕ, 0 < a k ∧ 0 < a (k + 1) ∧ a k * n = a (k + 1) * m := by
    induction h : m + n using Nat.strong_induction_on generalizing m n with
    | h s ih =>
      rcases lt_trichotomy m n with hlt | he | hgt
      · obtain ⟨k, hk, hk', e⟩ := ih (m + (n - m)) (by omega) m (n - m) hm (by omega) rfl
        rw [Nat.cast_sub hlt.le] at e
        refine ⟨2 * k + 1, ?_⟩
        rw [(ha.2 k).1, show 2 * k + 1 + 1 = 2 * k + 2 from rfl, (ha.2 k).2]
        exact ⟨hk, add_pos hk hk', by linarith⟩
      · have h1 : a 1 = 1 := (ha.2 0).1.trans ha.1
        exact ⟨0, by simp [ha.1, h1, he]⟩
      · obtain ⟨k, hk, hk', e⟩ := ih (m - n + n) (by omega) (m - n) n (by omega) hn rfl
        rw [Nat.cast_sub hgt.le] at e
        refine ⟨2 * k + 2, ?_⟩
        rw [(ha.2 k).2, show 2 * k + 2 + 1 = 2 * (k + 1) + 1 by omega, (ha.2 (k + 1)).1]
        exact ⟨add_pos hk hk', hk', by linarith⟩
  intro q hq
  have hnum := Rat.num_pos.mpr hq
  obtain ⟨k, _, hk, he⟩ := pairs q.num.toNat q.den (by omega) q.den_pos
  rw [← Int.cast_natCast (R := ℚ) q.num.toNat, Int.toNat_of_nonneg hnum.le] at he
  refine ⟨k + 1, Nat.succ_pos k, ?_⟩
  rw [Nat.add_sub_cancel]
  calc
    _ = (q.num : ℚ) / q.den := by
      rw [div_eq_div_iff hk.ne' (by exact_mod_cast q.den_ne_zero), he, mul_comm]
    _ = q := q.num_div_den
