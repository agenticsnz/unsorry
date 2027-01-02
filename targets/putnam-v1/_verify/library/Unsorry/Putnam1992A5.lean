import Mathlib

open Topology Filter Nat Function

theorem putnam_1992_a5 (a : ℕ → ℕ)
  (ha : a = fun n ↦ ite (Even {i | (digits 2 n).get i = 1}.ncard) 0 1) :
  ¬∃ k > 0, ∃ m > 0, ∀ j ≤ m - 1,
    a (k + j) = a (k + m + j) ∧ a (k + m + j) = a (k + 2 * m + j) := by
  let ones (s : List ℕ) := {i | s.get i = 1}.ncard
  have sumOnes (s : List ℕ) : ones s = ∑ i : Fin s.length, if s.get i = 1 then 1 else 0 := by
    simp [ones, Set.ncard_eq_toFinset_card', Finset.sum_boole]
  have cons (b : ℕ) (s : List ℕ) :
      ones (b :: s) = (if b = 1 then 1 else 0) + ones s := by
    rw [sumOnes, sumOnes]
    change (∑ i : Fin (s.length+1), if (b :: s).get i = 1 then 1 else 0) = _
    rw [Fin.sum_univ_succ]
    simp
  have value (i : ℕ) : a i = if Even (ones (digits 2 i)) then 0 else 1 := by rw [ha]
  have evenDigit (n : ℕ) : a (2*n) = a n := by
    by_cases hn : n = 0
    · simp [hn]
    rw [value, value, digits_base_mul (by decide) (by omega : 0 < n), cons]
    simp
  have adjacent (n : ℕ) : a (2*n) + a (2*n+1) = 1 := by
    rw [evenDigit, value, value, add_comm (2*n) 1,
      digits_add 2 (by decide) 1 n (by decide) (by simp), cons, if_pos rfl]
    simp only [Nat.even_iff]
    split_ifs <;> omega
  -- Removing the last bit preserves equality for indices with the same parity.
  have halve (i j : ℕ) (hp : i%2 = j%2) (he : a i = a j) : a (i/2) = a (j/2) := by
    by_cases h : i%2 = 0
    · rw [← evenDigit, ← evenDigit (j/2), show 2*(i/2) = i by omega,
        show 2*(j/2) = j by omega, he]
    have l := adjacent (i/2)
    have r := adjacent (j/2)
    rw [evenDigit, show 2*(i/2)+1 = i by omega] at l
    rw [evenDigit, show 2*(j/2)+1 = j by omega] at r
    omega
  rintro ⟨k, -, m, hm, h⟩
  induction m using Nat.strong_induction_on generalizing k with
  | h m ih =>
    by_cases even : 2 ∣ m
    · -- Sampling every other entry would give three identical shorter blocks.
      apply ih (m/2) (by omega) (k/2) (by omega)
      intro j hj
      obtain ⟨l,r⟩ := h (2*j) (by omega)
      have hl := halve _ _ (by omega) l
      have hr := halve _ _ (by omega) r
      rw [show (k+2*j)/2 = k/2+j by omega,
        show (k+m+2*j)/2 = k/2+m/2+j by omega] at hl
      rw [show (k+m+2*j)/2 = k/2+m/2+j by omega,
        show (k+2*m+2*j)/2 = k/2+2*(m/2)+j by omega] at hr
      exact ⟨hl,hr⟩
    -- For odd periods, adjacent entries in one of the two copies start at an even index.
    have period (j : ℕ) (hj : j ≤ m) : a (k+j) = a (k+m+j) := by
      by_cases hlt : j < m
      · exact (h j (by omega)).1
      rw [show j = m by omega, show k+m+m = k+2*m by omega]
      simpa using (h 0 (by omega)).2
    have pair (i : ℕ) (hi : 2 ∣ i) : a i + a (i+1) = 1 := by
      obtain ⟨r,rfl⟩ := hi
      exact adjacent r
    have step (j : ℕ) (hj : j < m) : a (k+j) + a (k+(j+1)) = 1 := by
      by_cases par : 2 ∣ k+j
      · rw [← add_assoc]
        exact pair _ par
      rw [period j (by omega), period (j+1) hj, ← add_assoc]
      exact pair _ (by omega)
    have alternating (j : ℕ) (hj : j ≤ m) :
        (2 ∣ j → a (k+j) = a k) ∧ (¬2 ∣ j → a (k+j) + a k = 1) := by
      induction j with
      | zero => simp
      | succ j prev =>
        obtain ⟨he, ho⟩ := prev (by omega)
        have s := step j hj
        constructor <;> intro par <;> omega
    have e := (alternating m le_rfl).2 even
    have z := period 0 (by omega)
    simp only [add_zero] at z
    omega
