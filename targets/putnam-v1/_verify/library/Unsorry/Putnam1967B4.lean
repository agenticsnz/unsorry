import Mathlib

open Nat Topology Filter

theorem putnam_1967_b4 (n : ℕ)
(lockers : ℕ → Set.Icc 1 n → Bool)
(npos : n ≥ 1)
(hlockers0 : ∀ i : Set.Icc 1 n, lockers 0 i = false)
(hlockersk : ∀ k ∈ Set.Icc 1 n, ∀ i : Set.Icc 1 n, lockers k i = if k ∣ i then !(lockers (k - 1) i) else (lockers (k - 1) i))
: ∀ i : Set.Icc 1 n, lockers n i ↔ (∃ j : ℤ, j ^ 2 = i) := by
  have hind : ∀ k ≤ n, ∀ i : Set.Icc 1 n,
      (lockers k i = true) ↔ Odd ((Finset.Icc 1 k).filter (fun d => d ∣ i.1)).card := by
    intro k hk
    induction k with
    | zero =>
      intro i
      rw [hlockers0 i]
      simp
    | succ k ih =>
      intro i
      have hk1 : k + 1 ∈ Set.Icc 1 n := ⟨by omega, hk⟩
      rw [hlockersk (k + 1) hk1 i, Nat.add_sub_cancel]
      have hIcc : Finset.Icc 1 (k + 1) = insert (k + 1) (Finset.Icc 1 k) := by
        ext d; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
      have hnot : k + 1 ∉ Finset.Icc 1 k := by simp
      rw [hIcc, Finset.filter_insert]
      by_cases hdvd : k + 1 ∣ i.1
      · simp only [hdvd, ↓reduceIte]
        have hnotf : k + 1 ∉ (Finset.Icc 1 k).filter (fun d => d ∣ i.1) := by
          intro h; exact hnot (Finset.mem_filter.mp h).1
        rw [Finset.card_insert_of_notMem hnotf, Bool.not_eq_true']
        have hprev := ih (by omega) i
        cases hval : lockers k i
        · simp only [hval, Bool.false_eq_true, false_iff] at hprev
          simp only [true_iff]
          rw [Nat.not_odd_iff_even] at hprev
          exact hprev.add_one
        · simp only [hval, true_iff] at hprev
          simp only [Bool.true_eq_false, false_iff]
          rw [Nat.not_odd_iff_even]
          exact hprev.add_one
      · simp only [hdvd, ↓reduceIte]
        exact ih (by omega) i
  intro i
  have hmax : max n 1 = n := Nat.max_eq_left npos
  have h1 := hind (max n 1) (le_of_eq hmax) i
  rw [hmax] at h1
  have hdiv_eq : (Finset.Icc 1 n).filter (fun d => d ∣ i.1) = i.1.divisors := by
    ext d
    simp only [Finset.mem_filter, Finset.mem_Icc, Nat.mem_divisors]
    have hi1 : 1 ≤ i.1 := i.2.1
    have hin : i.1 ≤ n := i.2.2
    constructor
    · rintro ⟨⟨_, _⟩, hd⟩
      exact ⟨hd, by omega⟩
    · rintro ⟨hd, _⟩
      have hd_pos : 1 ≤ d := Nat.pos_of_dvd_of_pos hd (by omega)
      have hd_le : d ≤ i.1 := Nat.le_of_dvd (by omega) hd
      exact ⟨⟨hd_pos, le_trans hd_le hin⟩, hd⟩
  rw [hdiv_eq] at h1
  rw [h1]
  let Slt := i.1.divisors.filter (fun d => d < i.1 / d)
  let Sgt := i.1.divisors.filter (fun d => i.1 / d < d)
  let Seq := i.1.divisors.filter (fun d => d = i.1 / d)
  have hhi_pos : 0 < i.1 := by have := i.2.1; omega
  have hbij : Slt.card = Sgt.card := by
    refine Finset.card_bij (fun d _ => i.1 / d) ?_ ?_ ?_
    · intro d hd
      simp only [Slt, Sgt, Finset.mem_filter, Nat.mem_divisors] at hd ⊢
      obtain ⟨⟨hdvd, hne⟩, hlt⟩ := hd
      have hd_pos : 0 < d := Nat.pos_of_dvd_of_pos hdvd hhi_pos
      have hdiv_dvd : i.1 / d ∣ i.1 := Nat.div_dvd_of_dvd hdvd
      have hdiv_div : i.1 / (i.1 / d) = d := Nat.div_div_self hdvd hne
      exact ⟨⟨hdiv_dvd, hne⟩, by rwa [hdiv_div]⟩
    · intro d1 hd1 d2 hd2 heq
      simp only [Slt, Finset.mem_filter, Nat.mem_divisors] at hd1 hd2
      dsimp only at heq
      have h1 := Nat.div_div_self hd1.1.1 hd1.1.2
      have h2 := Nat.div_div_self hd2.1.1 hd2.1.2
      rw [← h1, ← h2, heq]
    · intro e he
      simp only [Slt, Sgt, Finset.mem_filter, Nat.mem_divisors] at he ⊢
      obtain ⟨⟨hdvd, hne⟩, hgt⟩ := he
      have hdiv_dvd : i.1 / e ∣ i.1 := Nat.div_dvd_of_dvd hdvd
      have hdiv_div : i.1 / (i.1 / e) = e := Nat.div_div_self hdvd hne
      exact ⟨i.1 / e, ⟨⟨hdiv_dvd, hne⟩, by rwa [hdiv_div]⟩, hdiv_div⟩
  have hpart : i.1.divisors = Slt ∪ Sgt ∪ Seq := by
    ext d
    simp only [Slt, Sgt, Seq, Finset.mem_union, Finset.mem_filter]
    constructor
    · intro hd
      rcases lt_trichotomy d (i.1 / d) with hlt | heq | hgt
      · left; left; exact ⟨hd, hlt⟩
      · right; exact ⟨hd, heq⟩
      · left; right; exact ⟨hd, hgt⟩
    · rintro ((⟨hd, _⟩ | ⟨hd, _⟩) | ⟨hd, _⟩) <;> exact hd
  have hdisj1 : Disjoint Slt Sgt := by
    rw [Finset.disjoint_left]; intro d h1 h2
    simp only [Slt, Sgt, Finset.mem_filter] at h1 h2; omega
  have hdisj2 : Disjoint (Slt ∪ Sgt) Seq := by
    rw [Finset.disjoint_left]; intro d h1 h2
    simp only [Slt, Sgt, Seq, Finset.mem_union, Finset.mem_filter] at h1 h2
    rcases h1 with ⟨_, hlt⟩ | ⟨_, hgt⟩ <;> omega
  have hcard : i.1.divisors.card = 2 * Slt.card + Seq.card := by
    rw [hpart, Finset.card_union_of_disjoint hdisj2, Finset.card_union_of_disjoint hdisj1, hbij]
    omega
  rw [hcard]
  have hmem_Seq : ∀ d : ℕ, d ∈ Seq ↔ d * d = i.1 := by
    intro d
    simp only [Seq, Finset.mem_filter, Nat.mem_divisors]
    constructor
    · rintro ⟨⟨hdvd, _⟩, heq⟩
      have hmul := Nat.mul_div_cancel' hdvd
      rwa [← heq] at hmul
    · intro hsq
      have hd_pos : 0 < d := by
        by_contra h0; push_neg at h0
        have : d = 0 := by omega
        subst this; simp at hsq; omega
      have hdvd : d ∣ i.1 := ⟨d, hsq.symm⟩
      refine ⟨⟨hdvd, by omega⟩, ?_⟩
      rw [← hsq, Nat.mul_div_cancel_left d hd_pos]
  constructor
  · intro hodd
    have hSeq_ne : Seq.Nonempty := by
      by_contra hempty
      rw [Finset.not_nonempty_iff_eq_empty] at hempty
      rw [hempty, Finset.card_empty, add_zero] at hodd
      exact (Nat.not_odd_iff_even.mpr (even_two_mul Slt.card)) hodd
    obtain ⟨d, hd⟩ := hSeq_ne
    have hsq := (hmem_Seq d).mp hd
    refine ⟨(d : ℤ), ?_⟩
    rw [sq]
    exact_mod_cast hsq
  · rintro ⟨j, hj⟩
    let m : ℕ := j.natAbs
    have hmsq : m * m = i.1 := by
      have h1 : ((m : ℤ) ^ 2) = j ^ 2 := Int.natAbs_sq j
      rw [hj, sq] at h1
      exact_mod_cast h1
    have hSeq_sing : Seq = {m} := by
      ext d
      rw [hmem_Seq, Finset.mem_singleton]
      constructor
      · intro hdsq
        nlinarith
      · rintro rfl; exact hmsq
    rw [hSeq_sing, Finset.card_singleton]
    exact ⟨Slt.card, rfl⟩
