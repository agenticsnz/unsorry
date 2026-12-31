import Mathlib

theorem putnam_2006_a3 (x : ℤ → ℤ)
(hxlo : ∀ k : ℤ, 0 ≤ k ∧ k ≤ 2006 → x k = k)
(hxhi : ∀ k : ℤ, k ≥ 2006 → x (k + 1) = x k + x (k - 2005))
: (∃ i : ℕ, i > 0 ∧ ∀ j : Finset.range 2005, 2006 ∣ x (i + j)) := by
  let z (k : ℤ) : ZMod 2006 := x k
  -- Read the recurrence backwards, staying entirely in the specified range.
  have back (k : ℤ) (hk : 1 ≤ k) : z k = z (k + 2006) - z (k + 2005) := by
    have h := hxhi (k + 2005) (by omega)
    rw [show k + 2005 + 1 = k + 2006 by omega, add_sub_cancel_right] at h
    unfold z
    rw [h, Int.cast_add, add_sub_cancel_left]
  -- Two equal blocks of residues occur at starts separated by at least 4012.
  let state (a : ℕ) (t : Fin 2006) := z (4012 * a + (t.val : ℤ) + 1)
  obtain ⟨a, b, hab, he⟩ : ∃ a b, a < b ∧ state a = state b := by
    obtain ⟨a, b, hne, he⟩ := Finite.exists_ne_map_eq_of_infinite state
    rcases lt_or_gt_of_ne hne with h | h
    · exact ⟨a, b, h, he⟩
    · exact ⟨b, a, h, he.symm⟩
  let N : ℤ := 4012 * (b - (a : ℤ))
  have hN : 4012 ≤ N := by unfold N; omega
  have first : ∀ k : ℤ, 1 ≤ k → k ≤ 2006 → z k = z (N + k) := by
    have shift (m : ℕ) (h : ∀ k : ℤ, m + 1 ≤ k → k ≤ m + 2006 → z k = z (N + k)) :
        ∀ k : ℤ, 1 ≤ k → k ≤ 2006 → z k = z (N + k) := by
      induction m with
      | zero => simpa using h
      | succ m ih =>
        apply ih
        intro k lo hi
        by_cases h' : k = (m : ℤ) + 1
        · rw [back k (by omega), back (N + k) (by omega),
            h (k + 2006) (by omega) (by omega), h (k + 2005) (by omega) (by omega),
            add_assoc N k, add_assoc N k]
        · exact h k (by omega) (by omega)
    apply shift (4012 * a)
    intro k lo hi
    let t : Fin 2006 := ⟨(k - 4012 * a - 1).toNat, by omega⟩
    have ht : (t.val : ℤ) = k - 4012 * a - 1 := Int.toNat_of_nonneg (by omega)
    have h := congrFun he t
    change z (4012 * a + (t.val : ℤ) + 1) = z (4012 * b + (t.val : ℤ) + 1) at h
    rw [ht, show 4012 * (a : ℤ) + (k - 4012 * a - 1) + 1 = k by ring,
      show 4012 * (b : ℤ) + (k - 4012 * a - 1) + 1 = N + k by unfold N; ring] at h
    exact h
  have block (k : ℤ) (lo : 1 ≤ k) (hi : k ≤ 2006) : z (N + k) = (k : ZMod 2006) := by
    rw [← first k lo hi]
    exact congrArg (fun y : ℤ => (y : ZMod 2006)) (hxlo k ⟨by omega, hi⟩)
  -- The preceding block consists of ones, so its successive differences vanish.
  have ones (k : ℤ) (lo : -2004 ≤ k) (hi : k ≤ 1) : z (N + k) = 1 := by
    by_cases hk : k = 1
    · rw [hk, block 1 le_rfl (by decide), Int.cast_one]
    rw [back (N + k) (by omega), add_assoc, add_assoc,
      block (k + 2006) (by omega) (by omega), block (k + 2005) (by omega) (by omega),
      ← Int.cast_sub, show k + 2006 - (k + 2005) = 1 by ring, Int.cast_one]
  refine ⟨(N - 4009).toNat, by omega, ?_⟩
  intro j
  have hj : j.val < 2005 := Finset.mem_range.mp j.property
  apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 2006).mp
  change z ((↑(N - 4009).toNat : ℤ) + ↑j.val) = 0
  rw [Int.toNat_of_nonneg (by omega), back _ (by omega),
    show N - 4009 + j.val + 2006 = N + (j.val - 2003 : ℤ) by ring,
    show N - 4009 + j.val + 2005 = N + (j.val - 2004 : ℤ) by ring,
    ones _ (by omega) (by omega), ones _ (by omega) (by omega), sub_self]
