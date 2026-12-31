import Mathlib

open Filter Topology Metric

theorem putnam_1999_b6 (S : Finset ℤ)
  (hSgt : ∀ s, s ∈ S → s > 1)
  (hSgcd : ∀ n, ∃ s ∈ S, Int.gcd s n = 1 ∨ Int.gcd s n = s) :
  ∃ᵉ (s ∈ S) (t ∈ S), Prime (Int.gcd s t) := by
  classical
  have gt (s : ℤ) (hs : s ∈ S) : 1 < s.natAbs := by
    have := hSgt s hs
    omega
  let P (n : ℕ) := 0 < n ∧ ∀ s ∈ S, Nat.gcd s.natAbs n ≠ 1
  have hex : ∃ n, P n := by
    refine ⟨∏ s ∈ S, s.natAbs, Finset.prod_pos (fun s hs => by
      exact lt_trans Nat.zero_lt_one (gt s hs)), ?_⟩
    intro s hs
    rw [Nat.gcd_eq_left (Finset.dvd_prod_of_mem Int.natAbs hs)]
    exact (gt s hs).ne'
  let n := Nat.find hex
  obtain ⟨hn, hall⟩ : P n := Nat.find_spec hex
  obtain ⟨s, hs, h⟩ := hSgcd (n : ℤ)
  rw [Int.gcd_eq_natAbs, Int.natAbs_natCast] at h
  have hsn : s.natAbs ∣ n := by
    have he : Nat.gcd s.natAbs n = s.natAbs := by
      have he := h.resolve_left (hall s hs)
      omega
    exact he ▸ Nat.gcd_dvd_right s.natAbs n
  obtain ⟨p, hp, hps⟩ := Nat.exists_prime_and_dvd (gt s hs).ne'
  have hpn := hps.trans hsn
  have hm : ¬ P (n/p) := Nat.find_min hex (Nat.div_lt_self hn hp.one_lt)
  have hpos : 0 < n/p := Nat.div_pos (Nat.le_of_dvd hn hpn) hp.pos
  unfold P at hm
  replace hm := mt (And.intro hpos) hm
  push_neg at hm
  obtain ⟨t, ht, htq⟩ := hm
  have hcop : Nat.Coprime t.natAbs (n/p) := htq
  have hg : Nat.gcd t.natAbs n = p := by
    refine ((Nat.dvd_prime hp).mp ?_).resolve_left (hall t ht)
    apply (hcop.of_dvd_left (Nat.gcd_dvd_left _ _)).dvd_of_dvd_mul_left
    rw [Nat.div_mul_cancel hpn]
    exact Nat.gcd_dvd_right _ _
  refine ⟨s, hs, t, ht, ?_⟩
  rw [Int.gcd_eq_natAbs]
  have eq : Nat.gcd s.natAbs t.natAbs = p := by
    apply Nat.dvd_antisymm
    · rw [← hg]
      exact Nat.dvd_gcd (Nat.gcd_dvd_right _ _) ((Nat.gcd_dvd_left _ _).trans hsn)
    · exact Nat.dvd_gcd hps (hg ▸ Nat.gcd_dvd_left t.natAbs n)
  rw [eq]
  exact Nat.prime_iff.mp hp
