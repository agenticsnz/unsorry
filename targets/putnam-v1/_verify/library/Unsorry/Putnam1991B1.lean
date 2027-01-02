import Mathlib

open Filter Topology
abbrev putnam_1991_b1_solution : Set ℤ := {A : ℤ | ∃ x > 0, A = x ^ 2}

theorem putnam_1991_b1 (m S : ℤ → ℤ)
  (A : ℤ)
  (a : ℕ → ℤ)
  (hm : ∀ n, 0 ≤ n → (m n) ^ 2 ≤ n ∧ (∀ m' : ℤ, m' ^ 2 ≤ n → m' ≤ m n))
  (hS : ∀ n, 0 ≤ n → S n = n - (m n) ^ 2)
  (ha : a 0 = A ∧ (∀ k, a (k + 1) = a k + S (a k)))
  (hA : A > 0) :
  (∃ (K : ℕ) (c : ℕ), ∀ k ≥ K, a k = c) ↔ A ∈ putnam_1991_b1_solution := by
  have pos (k : ℕ) : 0 < a k := by
    induction k with
    | zero => rwa [ha.1]
    | succ k ih =>
      rw [ha.2, hS _ ih.le]
      linarith [(hm _ ih.le).1]
  constructor
  · rintro ⟨K, c, hc⟩
    have stable : a (K + 1) = a K := by rw [hc _ (by omega), hc _ le_rfl]
    rw [ha.2, hS _ (pos K).le] at stable
    have sq : ∃ x : ℤ, 0 < x ∧ a K = x ^ 2 := by
      refine ⟨m (a K), (show 1 ≤ m (a K) from (hm _ (pos K).le).2 1 (by
        have := pos K
        norm_num
        omega)), by linarith⟩
    -- A nonsquare between r^2 and (r+1)^2 cannot land on a square:
    -- it stays below (r+2)^2 and has the wrong parity for (r+1)^2.
    have back (k : ℕ) (h : ∃ x : ℤ, 0 < x ∧ a k = x ^ 2) :
        ∃ x : ℤ, 0 < x ∧ a 0 = x ^ 2 := by
      induction k with
      | zero => exact h
      | succ k ih =>
        apply ih
        obtain ⟨x, hx, he⟩ := h
        rw [ha.2, hS _ (pos k).le] at he
        obtain ⟨hl, hmax⟩ := hm _ (pos k).le
        let r := m (a k)
        have hr : 1 ≤ r := hmax 1 (by have := pos k; norm_num; omega)
        have hu : a k < (r + 1) ^ 2 := by
          by_contra! h'
          have hle : r + 1 ≤ r := hmax _ h'
          omega
        change r ^ 2 ≤ a k at hl
        change a k + (a k - r ^ 2) = x ^ 2 at he
        have lo : r ≤ x := by nlinarith
        have hi : x < r + 2 := by nlinarith
        rcases (show x = r ∨ x = r + 1 by omega) with h0 | h1
        · exact ⟨x, hx, by rw [h0] at he ⊢; linarith⟩
        · rw [h1] at he
          ring_nf at he
          omega
    rw [← ha.1]
    exact back K sq
  · rintro ⟨x, hx, hsq⟩
    have he : m A = x := by
      obtain ⟨hl, hu⟩ := hm A hA.le
      have hle := hu x hsq.ge
      nlinarith
    have hz : S A = 0 := by rw [hS A hA.le, he, ← hsq, sub_self]
    refine ⟨0, A.toNat, ?_⟩
    intro k _
    rw [Int.toNat_of_nonneg hA.le]
    induction k with
    | zero => exact ha.1
    | succ k ih => rw [ha.2, ih (Nat.zero_le _), hz, add_zero]
