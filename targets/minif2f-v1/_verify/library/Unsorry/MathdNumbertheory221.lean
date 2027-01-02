import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_221 (S : Finset ℕ)
  (h₀ : ∀ x : ℕ, x ∈ S ↔ 0 < x ∧ x < 1000 ∧ x.divisors.card = 3) : S.card = 11 := by
  have hs : S = ((Finset.range 32).filter Nat.Prime).image (fun p => p ^ 2) := by
    ext x
    rw [h₀, Finset.mem_image]
    constructor
    · rintro ⟨hx,hu,hc⟩
      have hn : x ≠ 1 := by
        intro h
        have := (Nat.divisors_card_eq_one_iff x).mpr h
        omega
      obtain ⟨p,hp,hd⟩ := Nat.exists_prime_and_dvd hn
      have hpx : p ≠ x := by
        intro h
        rw [← h,hp.divisors] at hc
        have hle : ({1,p} : Finset ℕ).card ≤ 2 := Finset.card_le_two
        omega
      have hsub : ({1,p,x} : Finset ℕ) ⊆ x.divisors := by
        intro a ha
        simp only [Finset.mem_insert, Finset.mem_singleton] at ha
        rw [Nat.mem_divisors]
        refine ⟨?_,hx.ne'⟩
        rcases ha with rfl|rfl|rfl
        · exact one_dvd _
        · exact hd
        · exact dvd_refl _
      have he : ({1,p,x} : Finset ℕ) = x.divisors := by
        apply Finset.eq_of_subset_of_card_le hsub
        rw [hc]
        simp [hp.ne_one.symm, hn.symm, hpx]
      obtain ⟨q,hq⟩ := hd
      have hq' : q ∈ x.divisors := Nat.mem_divisors.mpr ⟨⟨p,by rw [hq,mul_comm]⟩,hx.ne'⟩
      rw [← he] at hq'
      simp only [Finset.mem_insert, Finset.mem_singleton] at hq'
      have hqp : q = p := by
        rcases hq' with h|h|h
        · rw [h,mul_one] at hq
          exact False.elim (hpx hq.symm)
        · exact h
        · rw [h] at hq
          nlinarith [hp.two_le]
      rw [hqp,← pow_two] at hq
      refine ⟨p,Finset.mem_filter.mpr ⟨Finset.mem_range.mpr ?_,hp⟩,hq.symm⟩
      by_contra! h
      nlinarith
    · rintro ⟨p,hm,rfl⟩
      obtain ⟨hp,hpr⟩ := Finset.mem_filter.mp hm
      have h : p ≤ 31 := Nat.le_of_lt_succ (Finset.mem_range.mp hp)
      refine ⟨pow_pos hpr.pos _, ?_, ?_⟩
      · nlinarith
      · rw [Nat.divisors_prime_pow hpr, Finset.card_map, Finset.card_range]
  rw [hs]
  decide
