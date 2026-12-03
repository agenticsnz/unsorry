import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold

/-- Label an element one level above its highest proper divisor in the set. -/
theorem putnam_1966_b4_labeling (S : Finset ℕ) :
    ∃ g : ℕ → ℕ, (∀ i ∈ S, 1 ≤ g i) ∧
      (∀ i ∈ S, ∀ j ∈ S, j ∣ i → j ≠ i → g j < g i) ∧
      (∀ i ∈ S, g i = 1 ∨ ∃ j ∈ S, j ∣ i ∧ j ≠ i ∧ g i = g j + 1) := by
  let pred (i : ℕ) := S.filter (fun j => j ∣ i ∧ j ≠ i)
  have mem_pred {i j : ℕ} : j ∈ pred i ↔ j ∈ S ∧ j ∣ i ∧ j ≠ i := Finset.mem_filter
  have decrease (i j : ℕ) (hj : j ∈ pred i) : (pred j).card < (pred i).card := by
    obtain ⟨_, hji, hne⟩ := mem_pred.mp hj
    apply Finset.card_lt_card
    constructor
    · intro k hk
      obtain ⟨hkS, hkj, _⟩ := mem_pred.mp hk
      refine mem_pred.mpr ⟨hkS, Nat.dvd_trans hkj hji, ?_⟩
      rintro rfl
      exact hne (Nat.dvd_antisymm hji hkj)
    · intro hsub
      exact (mem_pred.mp (hsub hj)).2.2 rfl
  let step (i : ℕ) (prev : ∀ j, (pred j).card < (pred i).card → ℕ) : ℕ :=
    (pred i).attach.sup (fun j => prev j.val (decrease i j.val j.property)) + 1
  let wf := (measure (fun i => (pred i).card)).wf
  let g : ℕ → ℕ := wf.fix (C := fun _ => ℕ) step
  have level (i) : g i = (pred i).sup g + 1 := calc
    g i = step i (fun j _ => g j) := WellFounded.fix_eq _ _ _
    _ = (pred i).sup g + 1 := congrArg (fun k : ℕ => k + 1) (Finset.sup_attach _ _)
  refine ⟨g, ?_, ?_, ?_⟩
  · intro i _
    rw [level i]
    omega
  · intro i _ j hj hji hne
    rw [level i]
    exact Nat.lt_succ_of_le (Finset.le_sup (f := g) (mem_pred.mpr ⟨hj, hji, hne⟩))
  · intro i _
    by_cases h : (pred i).Nonempty
    · obtain ⟨j, hj, hmax⟩ := (pred i).exists_mem_eq_sup h g
      obtain ⟨hjS, hji, hne⟩ := mem_pred.mp hj
      exact Or.inr ⟨j, hjS, hji, hne, by rw [level i, hmax]⟩
    · left
      rw [level i, Finset.not_nonempty_iff_eq_empty.mp h]
      rfl
