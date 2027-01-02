import Mathlib

open Set Nat Polynomial Filter Topology
abbrev putnam_1974_b6_solution : (ℕ × ℕ × ℕ) := ((2^1000 - 1)/3, (2^1000 - 1)/3, 1 + (2^1000 - 1)/3)

private def tally (s : Finset ℤ) (r : ℕ) :=
  (s.powerset.filter fun t => t.card % 3 = r).card

private lemma tally_insert {s : Finset ℤ} {x : ℤ} (hx : x ∉ s)
    (r l : ℕ) (step : ∀ k : ℕ, (k + 1) % 3 = r ↔ k % 3 = l) :
    tally (insert x s) r = tally s r + tally s l := by
  have miss {u : Finset ℤ} (h : u ∈ s.powerset) : x ∉ u :=
    fun he => hx (Finset.mem_powerset.mp h he)
  have hf : (s.powerset.filter fun t => (insert x t : Finset ℤ).card % 3 = r) =
      (s.powerset.filter fun t => t.card % 3 = l) := by
    apply Finset.filter_congr
    intro t ht
    rw [Finset.card_insert_of_notMem (miss ht)]
    exact step _
  unfold tally
  rw [Finset.powerset_insert, Finset.filter_union, Finset.filter_image, hf,
    Finset.card_union_of_disjoint]
  · congr 1
    apply Finset.card_image_iff.mpr
    intro u hu v hv he
    have eu := miss (Finset.mem_filter.mp hu).1
    have ev := miss (Finset.mem_filter.mp hv).1
    simpa only [Finset.erase_insert eu, Finset.erase_insert ev] using
      congrArg (fun t : Finset ℤ => t.erase x) he
  · apply Finset.disjoint_left.mpr
    intro t ht hi
    obtain ⟨u, _, rfl⟩ := Finset.mem_image.mp hi
    exact miss (Finset.mem_filter.mp ht).1 (Finset.mem_insert_self _ _)

private def offsets (k : ℕ) : ℤ × ℤ :=
  match k % 6 with
  | 0 => (-1, -1)
  | 1 => (0, -1)
  | 2 => (1, 0)
  | 3 => (1, 1)
  | 4 => (0, 1)
  | _ => (-1, 0)

private lemma offsets_next (k : ℕ) :
    offsets (k+1) = ((offsets k).1 - (offsets k).2, (offsets k).1) := by
  unfold offsets
  rw [Nat.add_mod]
  have h := Nat.mod_lt k (by decide : 0 < 6)
  generalize k % 6 = j at *
  interval_cases j <;> decide

private lemma tally_invariant (s : Finset ℤ) :
    tally s 0 + tally s 1 + tally s 2 = 2 ^ s.card ∧
    ((tally s 1 : ℤ) - tally s 0, (tally s 2 : ℤ) - tally s 0) = offsets s.card := by
  induction s using Finset.induction_on with
  | empty => decide
  | @insert x s hx ih =>
    obtain ⟨tot, he⟩ := ih
    rw [tally_insert hx 0 2 (by intro k; omega), tally_insert hx 1 0 (by intro k; omega),
      tally_insert hx 2 1 (by intro k; omega), Finset.card_insert_of_notMem hx,
      offsets_next, ← he, _root_.pow_succ]
    constructor
    · omega
    · apply Prod.ext <;> simp only <;> omega

theorem putnam_1974_b6 (n : ℤ)
(hn : n = 1000)
(count0 count1 count2 : ℕ)
(hcount0 : count0 = {S | S ⊆ Finset.Icc 1 n ∧ S.card ≡ 0 [MOD 3]}.ncard)
(hcount1 : count1 = {S | S ⊆ Finset.Icc 1 n ∧ S.card ≡ 1 [MOD 3]}.ncard)
(hcount2 : count2 = {S | S ⊆ Finset.Icc 1 n ∧ S.card ≡ 2 [MOD 3]}.ncard)
: (count0, count1, count2) = putnam_1974_b6_solution := by
  subst n
  let s := Finset.Icc (1 : ℤ) 1000
  have convert_count (r : ℕ) (hr : r < 3) :
      {S | S ⊆ s ∧ S.card ≡ r [MOD 3]}.ncard = tally s r := by
    unfold tally
    rw [← Set.ncard_coe_finset]
    congr 1
    ext t
    simp only [Set.mem_setOf_eq, Finset.mem_coe, Finset.mem_filter,
      Finset.mem_powerset, Nat.ModEq, Nat.mod_eq_of_lt hr]
  rw [hcount0, hcount1, hcount2, convert_count 0 (by decide), convert_count 1 (by decide),
    convert_count 2 (by decide)]
  obtain ⟨tot, eq⟩ := tally_invariant s
  have size : s.card = 1000 := by rw [Int.card_Icc]; decide
  rw [size] at tot eq
  rw [show offsets 1000 = (0, 1) by decide, Prod.mk.injEq] at eq
  unfold putnam_1974_b6_solution
  rw [Prod.mk.injEq, Prod.mk.injEq]
  omega
