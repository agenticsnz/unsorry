import Mathlib

section

-- Integer vectors of dimension n and taxicab norm at most m.
private abbrev Vectors (m n : ℕ) := {x : Fin n → ℤ // ∑ i, |x i| ≤ (m : ℤ)}

private def stepOut (a : ℤ) := if 0 < a then a + 1 else a - 1

private lemma stepOut_abs (a : ℤ) : |stepOut a| = |a| + 1 := by
  unfold stepOut
  simp only [abs_eq_max_neg]
  split <;> omega

private lemma splitVectors (m n : ℕ) :
    ENat.card (Vectors (m + 1) (n + 1)) =
      ENat.card (Vectors (m + 1) n) + (ENat.card (Vectors m n) + ENat.card (Vectors m (n + 1))) := by
  let D := Vectors (m + 1) n ⊕ (Vectors m n ⊕ Vectors m (n + 1))
  -- First coordinates 0 and 1 are reserved for the two shorter vectors.
  let pack : D → Fin (n + 1) → ℤ
    | .inl u => Fin.cons 0 u.val
    | .inr (.inl u) => Fin.cons 1 u.val
    | .inr (.inr u) => Fin.cons (stepOut (u.val 0)) (fun i => u.val i.succ)
  have good (u : D) : ∑ i, |pack u i| ≤ ((m + 1 : ℕ) : ℤ) := by
    rw [Fin.sum_univ_succ]
    rcases u with u | u | u
    · simpa [pack] using u.property
    · have h := u.property
      simp only [pack, Fin.cons_zero, Fin.cons_succ, abs_one, Nat.cast_add, Nat.cast_one]
      omega
    · have h := u.property
      rw [Fin.sum_univ_succ] at h
      simp only [pack, Fin.cons_zero, Fin.cons_succ, stepOut_abs, Nat.cast_add, Nat.cast_one]
      omega
  let enc (u : D) : Vectors (m + 1) (n + 1) := ⟨pack u, good u⟩
  have inj : Function.Injective enc := by
    rintro (u | u | u) (v | v | v) h <;>
      have e := congrArg Subtype.val h <;>
      have a := congrFun e 0 <;>
      have b := fun i : Fin n => congrFun e i.succ <;>
      simp only [enc, pack, Fin.cons_zero, Fin.cons_succ] at a b
    · exact congrArg Sum.inl (Subtype.ext (funext b))
    · omega
    · unfold stepOut at a; split at a <;> omega
    · omega
    · exact congrArg Sum.inr (congrArg Sum.inl (Subtype.ext (funext b)))
    · unfold stepOut at a; split at a <;> omega
    · unfold stepOut at a; split at a <;> omega
    · unfold stepOut at a; split at a <;> omega
    · apply congrArg Sum.inr
      apply congrArg Sum.inr
      apply Subtype.ext
      funext i
      refine Fin.cases ?_ b i
      unfold stepOut at a
      split_ifs at a <;> omega
  have surj : Function.Surjective enc := by
    rintro ⟨x, hx⟩
    rw [Fin.sum_univ_succ, Nat.cast_add, Nat.cast_one] at hx
    by_cases hz : x 0 = 0
    · rw [hz, abs_zero, zero_add] at hx
      refine ⟨.inl ⟨fun i => x i.succ, by simpa using hx⟩, Subtype.ext ?_⟩
      change Fin.cons (α := fun _ => ℤ) 0 (fun i => x i.succ) = x
      rw [← hz]
      exact Fin.cons_self_tail x
    by_cases ho : x 0 = 1
    · rw [ho, abs_one] at hx
      refine ⟨.inr (.inl ⟨fun i => x i.succ, by
        change (∑ i : Fin n, |x i.succ|) ≤ (m : ℤ)
        omega⟩), Subtype.ext ?_⟩
      change Fin.cons (α := fun _ => ℤ) 1 (fun i => x i.succ) = x
      rw [← ho]
      exact Fin.cons_self_tail x
    let k := if x 0 > 1 then x 0 - 1 else x 0 + 1
    have hk : stepOut k = x 0 := by
      unfold k stepOut
      split_ifs <;> omega
    let y : Fin (n + 1) → ℤ := Fin.cons k (fun i => x i.succ)
    have hy : ∑ i, |y i| ≤ (m : ℤ) := by
      rw [Fin.sum_univ_succ]
      simp only [y, Fin.cons_zero, Fin.cons_succ]
      rw [← hk, stepOut_abs] at hx
      omega
    refine ⟨.inr (.inr ⟨y, hy⟩), Subtype.ext ?_⟩
    funext i
    refine Fin.cases ?_ (fun j => ?_) i <;> simp [enc, pack, y, hk]
  rw [← ENat.card_congr (Equiv.ofBijective enc ⟨inj, surj⟩)]
  unfold D
  rw [ENat.card_sum, ENat.card_sum]

private lemma vectors_zero (m n : ℕ) (h : m = 0 ∨ n = 0) : ENat.card (Vectors m n) = 1 := by
  apply ENat.card_eq_one_iff_unique.mpr
  refine ⟨⟨⟨⟨0, by simp⟩⟩, ?_⟩⟩
  rintro ⟨x, hx⟩
  apply Subtype.ext
  funext i
  change x i = 0
  rcases h with rfl | rfl
  · have hle : |x i| ≤ ∑ j, |x j| :=
      Finset.single_le_sum (f := fun j => |x j|) (fun _ _ => abs_nonneg _) (Finset.mem_univ i)
    exact abs_nonpos_iff.mp (hle.trans (by simpa using hx))
  · exact Fin.elim0 i

private lemma vectors_symm (m n : ℕ) : ENat.card (Vectors m n) = ENat.card (Vectors n m) := by
  induction m generalizing n with
  | zero => rw [vectors_zero _ _ (.inl rfl), vectors_zero _ _ (.inr rfl)]
  | succ m ih =>
    induction n with
    | zero => rw [vectors_zero _ _ (.inr rfl), vectors_zero _ _ (.inl rfl)]
    | succ n jh =>
      rw [splitVectors, splitVectors (n) m, jh, ih n, ih (n + 1)]
      rw [add_comm (ENat.card (Vectors n m)), add_left_comm, add_comm (ENat.card (Vectors n (m + 1)))]

end

open Nat Set

theorem putnam_2005_b4 (m n : ℤ)
(mnpos : m > 0 ∧ n > 0)
(f : ℤ → ℤ → ℕ)
(hf : ∀ m' > 0, ∀ n' > 0, f m' n' = Set.encard {x : Finset.Icc 1 n' → ℤ | ∑ i : Finset.Icc 1 n', |x i| ≤ m'})
: f m n = f n m := by
  have hcard (a b : ℤ) (ha : 0 < a) (hb : 0 < b) :
      (f a b : ℕ∞) = ENat.card (Vectors a.toNat b.toNat) := by
    classical
    let e : (Finset.Icc 1 b) ≃ Fin b.toNat :=
      Fintype.equivFinOfCardEq (by rw [Fintype.card_coe, Int.card_Icc]; simp)
    rw [hf a ha b hb]
    apply ENat.card_congr
    refine Equiv.subtypeEquiv (e.arrowCongr (Equiv.refl ℤ)) ?_
    intro x
    change (∑ i, |x i|) ≤ a ↔ (∑ j, |x (e.symm j)|) ≤ (a.toNat : ℤ)
    rw [e.symm.sum_comp (fun i => |x i|), Int.toNat_of_nonneg ha.le]
  apply Nat.cast_injective (R := ℕ∞)
  rw [hcard m n mnpos.1 mnpos.2, hcard n m mnpos.2 mnpos.1, vectors_symm]
