import Mathlib

theorem putnam_1993_a6 (seq : ℕ → ℤ)
(hseq23 : ∀ n, seq n = 2 ∨ seq n = 3)
(hseq2inds : ∀ n, seq n = 2 ↔ (∃ N : ℕ, n = ∑ i : Fin N, (seq i + 1)))
: ∃ r : ℝ, ∀ n, seq n = 2 ↔ (∃ m : ℤ, n + 1 = 1 + Int.floor (r * m)) := by
  let r := 2 + Real.sqrt 3
  have hr : 3 < r := by
    unfold r
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 3 by norm_num), Real.sqrt_nonneg 3]
  have hr' : r < 4 := by
    unfold r
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 3 by norm_num)]
  have hrpos : 0 < r := by linarith
  have rat : r*(4-r) = 1 := by
    unfold r
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 3 by norm_num)]
  let F (m : ℤ) := ⌊r*m⌋
  let D (k : ℤ) := 4*k - F k
  -- D is the lower inverse of F, since 4-r is the reciprocal of r.
  have lower (k m : ℤ) : D k ≤ m ↔ k ≤ F m := by
    unfold D F
    rw [sub_le_comm, Int.le_floor, Int.le_floor]
    push_cast
    rw [← mul_le_mul_iff_right₀ hrpos]
    have e := congrArg (fun y : ℝ => y*k) rat
    constructor <;> intro h <;> linarith
  have jump (k : ℤ) : (∃ m : ℤ, k = F m) ↔ D k < D (k+1) := by
    constructor
    · rintro ⟨m, em⟩
      have h := (lower k m).mpr em.le
      have g := (lower (k+1) m).not.mpr (by omega)
      omega
    · intro h
      have h₁ := (lower k (D k)).mp le_rfl
      have h₂ := (lower (k+1) (D k)).not.mp (by omega)
      exact ⟨D k, by omega⟩
  have close (k : ℤ) : F k + 3 ≤ F (k+1) ∧ F (k+1) ≤ F k + 4 := by
    have h := Int.floor_le (r*k)
    have e := Int.lt_floor_add_one (r*k)
    unfold F
    constructor
    · rw [Int.le_floor]
      push_cast
      linarith
    · apply Int.le_of_lt_add_one
      rw [Int.floor_lt]
      push_cast
      linarith
  let S (m : ℕ) := ∑ i ∈ Finset.range m, (seq i + 1)
  have growth (m : ℕ) : 3*(m:ℤ) ≤ S m := by
    calc
      _ = ∑ _i ∈ Finset.range m, (3:ℤ) := by simp [mul_comm]
      _ ≤ _ := Finset.sum_le_sum fun i _ => by have := hseq23 i; omega
  have rule (k : ℕ) : seq k = 2 ↔ ∃ m : ℕ, (k:ℤ) = S m := by
    simp only [hseq2inds, S, ← Fin.sum_univ_eq_sum_range (fun i => seq i + 1)]
  have index (k : ℕ) (ih : ∀ m ≤ k, S m = F m) :
      seq k = 2 ↔ ∃ m : ℤ, (k:ℤ) = F m := by
    rw [rule]
    constructor
    · rintro ⟨m, e⟩
      have := growth m
      exact ⟨m, e.trans (ih m (by omega))⟩
    · rintro ⟨m, e⟩
      have e' : (k:ℝ) ≤ r*m := by
        have t : ((k:ℤ):ℝ) ≤ r*m := by rw [e]; exact Int.floor_le _
        simpa using t
      have m₀ : 0 ≤ m := by
        by_contra! h
        have h' : (m:ℝ) < 0 := by exact_mod_cast h
        linarith [mul_neg_of_pos_of_neg hrpos h', Nat.cast_nonneg (α := ℝ) k]
      obtain ⟨m,rfl⟩ := Int.eq_ofNat_of_zero_le m₀
      have g : 3*(m:ℤ) ≤ F m := by
        rw [show F ↑m = ⌊r*↑(m:ℤ)⌋ by rfl, Int.le_floor]
        push_cast
        exact mul_le_mul_of_nonneg_right hr.le (by positivity)
      exact ⟨m, e.trans (ih m (by omega)).symm⟩
  have formula (m : ℕ) : S m = F m := by
    induction m using Nat.strong_induction_on with
    | h m ih =>
      cases m with
      | zero => simp [S,F]
      | succ k =>
        have e := (index k fun i hi => ih i (by omega)).trans (jump k)
        unfold D at e
        have hs : S (k+1) = S k + (seq k + 1) := Finset.sum_range_succ _ _
        rw [hs, ih k (by omega), Nat.cast_succ]
        have := hseq23 k
        obtain ⟨u,v⟩ := close k
        omega
  refine ⟨r, fun k => ?_⟩
  rw [index k (fun i _ => formula i)]
  exact exists_congr fun m => by unfold F; omega
