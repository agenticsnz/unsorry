import Mathlib.Data.Set.Countable
import Mathlib.Order.Interval.Finset.Nat

abbrev putnam_1989_b4_solution : Prop := True

theorem putnam_1989_b4 :
  (∃ S : Type,
    Countable S ∧ Infinite S ∧
    ∃ C : Set (Set S),
      ¬Countable C ∧
      (∀ R ∈ C, R ≠ ∅) ∧
      (∀ A ∈ C, ∀ B ∈ C, A ≠ B → (A ∩ B).Finite)
  ) ↔ putnam_1989_b4_solution := by
  classical
  refine iff_true_intro ?_
  -- Record both the length and the occupied positions of each finite prefix.
  let node (s : Set ℕ) (n : ℕ) : ℕ × Finset ℕ :=
    (n, (Finset.range n).filter (· ∈ s))
  let branch (s : Set ℕ) := Set.range (node s)
  have agree {s t : Set ℕ} {i n : ℕ} (hi : i < n) (h : node s n ∈ branch t) :
      i ∈ s ↔ i ∈ t := by
    obtain ⟨m, hm⟩ := h
    have hmn : m = n := congrArg Prod.fst hm
    subst m
    have he := congrArg (fun x : ℕ × Finset ℕ => i ∈ x.2) hm.symm
    simpa [node, hi] using Iff.of_eq he
  have hinj : Function.Injective branch := by
    intro s t h
    apply Set.ext
    intro i
    apply agree (Nat.lt_succ_self i)
    rw [← h]
    exact Set.mem_range_self _
  refine ⟨ℕ × Finset ℕ, inferInstance, inferInstance, Set.range branch, ?_, ?_, ?_⟩
  · rintro ⟨⟨encode, hencode⟩⟩
    exact Function.cantor_injective _ (hencode.comp (Set.rangeFactorization_injective.mpr hinj))
  · rintro _ ⟨s, rfl⟩
    exact (Set.range_nonempty (node s)).ne_empty
  · rintro _ ⟨s, rfl⟩ _ ⟨t, rfl⟩ hne
    -- One differing position bounds the length of every common prefix.
    have hd : ¬ ∀ i, i ∈ s ↔ i ∈ t := fun h => hne (congrArg branch (Set.ext h))
    obtain ⟨i, hi⟩ := not_forall.mp hd
    refine ((Set.finite_Iic i).image (node s)).subset ?_
    rintro _ ⟨⟨n, rfl⟩, hn⟩
    exact ⟨n, le_of_not_gt (fun h => hi (agree h hn)), rfl⟩
