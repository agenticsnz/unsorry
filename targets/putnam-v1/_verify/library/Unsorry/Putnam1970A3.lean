import Mathlib

open Metric Set EuclideanGeometry
abbrev putnam_1970_a3_solution : ℕ × ℕ := (3, 1444)

private lemma digits_10_mod_1000 (m : ℕ) (hlen : 3 ≤ (Nat.digits 10 m).length)
    (h1 : (Nat.digits 10 m)[1]! = (Nat.digits 10 m)[0]!)
    (h2 : (Nat.digits 10 m)[2]! = (Nat.digits 10 m)[0]!) :
    m % 1000 = 111 * (Nat.digits 10 m)[0]! := by
  have hof : Nat.ofDigits 10 (Nat.digits 10 m) = m := Nat.ofDigits_digits 10 m
  rcases hdig : Nat.digits 10 m with _ | ⟨d0, _ | ⟨d1, _ | ⟨d2, rest⟩⟩⟩
  · simp [hdig] at hlen
  · simp [hdig] at hlen
  · simp [hdig] at hlen
  · rw [hdig] at hof h1 h2
    simp only [List.getElem!_eq_getElem?_getD, List.getElem?_cons_zero, List.getElem?_cons_succ,
      Option.getD_some] at h1 h2 ⊢
    rw [h1, h2] at hof
    simp only [Nat.ofDigits_cons] at hof
    have hd0 : d0 < 10 := by
      have hmem : d0 ∈ Nat.digits 10 m := by rw [hdig]; simp
      exact Nat.digits_lt_base (by norm_num) hmem
    omega

private lemma digits_10_mod_10000 (m : ℕ) (hlen : 4 ≤ (Nat.digits 10 m).length)
    (h1 : (Nat.digits 10 m)[1]! = (Nat.digits 10 m)[0]!)
    (h2 : (Nat.digits 10 m)[2]! = (Nat.digits 10 m)[0]!)
    (h3 : (Nat.digits 10 m)[3]! = (Nat.digits 10 m)[0]!) :
    m % 10000 = 1111 * (Nat.digits 10 m)[0]! := by
  have hof : Nat.ofDigits 10 (Nat.digits 10 m) = m := Nat.ofDigits_digits 10 m
  rcases hdig : Nat.digits 10 m with _ | ⟨d0, _ | ⟨d1, _ | ⟨d2, _ | ⟨d3, rest⟩⟩⟩⟩
  · simp [hdig] at hlen
  · simp [hdig] at hlen
  · simp [hdig] at hlen
  · simp [hdig] at hlen
  · rw [hdig] at hof h1 h2 h3
    simp only [List.getElem!_eq_getElem?_getD, List.getElem?_cons_zero, List.getElem?_cons_succ,
      Option.getD_some] at h1 h2 h3 ⊢
    rw [h1, h2, h3] at hof
    simp only [Nat.ofDigits_cons] at hof
    have hd0 : d0 < 10 := by
      have hmem : d0 ∈ Nat.digits 10 m := by rw [hdig]; simp
      exact Nat.digits_lt_base (by norm_num) hmem
    omega

private lemma no_four_equal_sq_digits :
    ∀ r : Fin 80, ∀ d : Fin 10, d.1 ≠ 0 → (r.1 * r.1) % 80 ≠ (1111 * d.1) % 80 := by
  decide

private lemma no_small_three_equal_sq :
    ∀ n : Fin 38, ¬ (100 ≤ n.1 ^ 2 ∧ n.1 ^ 2 % 10 ≠ 0 ∧ n.1 ^ 2 % 1000 = 111 * (n.1 ^ 2 % 10)) := by
  decide

theorem putnam_1970_a3 (L : ℕ → ℕ)
(hL : ∀ n : ℕ, L n ≤ (Nat.digits 10 n).length ∧
(∀ k : ℕ, k < L n → (Nat.digits 10 n)[k]! = (Nat.digits 10 n)[0]!) ∧
(L n ≠ (Nat.digits 10 n).length → (Nat.digits 10 n)[L n]! ≠ (Nat.digits 10 n)[0]!))
: (∃ n : ℕ, (Nat.digits 10 (n^2))[0]! ≠ 0 ∧ L (n^2) = putnam_1970_a3_solution.1) ∧
(∀ n : ℕ, (Nat.digits 10 (n^2))[0]! ≠ 0 → L (n^2) ≤ putnam_1970_a3_solution.1) ∧
(∃ m : ℕ, m^2 = putnam_1970_a3_solution.2) ∧
L (putnam_1970_a3_solution.2) = putnam_1970_a3_solution.1 ∧
(Nat.digits 10 putnam_1970_a3_solution.2)[0]! ≠ 0 ∧
∀ n : ℕ, (Nat.digits 10 (n^2))[0]! ≠ 0 ∧ L (n^2) = putnam_1970_a3_solution.1 → n^2 ≥ putnam_1970_a3_solution.2 := by
  dsimp only [putnam_1970_a3_solution]
  have hdig1444 : Nat.digits 10 1444 = [4, 4, 4, 1] := by
    rw [Nat.digits_def' (by norm_num) (by norm_num)]
    norm_num
  have hL1444 : L 1444 = 3 := by
    obtain ⟨hle, hlt, hne⟩ := hL 1444
    rw [hdig1444] at hle hlt hne
    simp only [List.length_cons, List.length_nil] at hle hne
    by_cases h3 : L 1444 = 3
    · exact h3
    · exfalso
      have hcases : L 1444 = 0 ∨ L 1444 = 1 ∨ L 1444 = 2 ∨ L 1444 = 4 := by omega
      rcases hcases with h0 | h1 | h2 | h4
      · exact hne (by omega) (by rw [h0])
      · exact hne (by omega) (by rw [h1]; decide)
      · exact hne (by omega) (by rw [h2]; decide)
      · have := hlt 3 (by omega)
        revert this; decide
  have hd0_1444 : (Nat.digits 10 1444)[0]! ≠ 0 := by rw [hdig1444]; decide
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact ⟨38, by rw [show (38 : ℕ) ^ 2 = 1444 by norm_num]; exact hd0_1444,
      by rw [show (38 : ℕ) ^ 2 = 1444 by norm_num]; exact hL1444⟩
  · intro n hn0
    by_contra hgt
    push_neg at hgt
    obtain ⟨hle, hlt, _⟩ := hL (n ^ 2)
    have h4 : 4 ≤ (Nat.digits 10 (n ^ 2)).length := by omega
    have hmod := digits_10_mod_10000 (n ^ 2) h4 (hlt 1 (by omega)) (hlt 2 (by omega))
      (hlt 3 (by omega))
    have hd_lt : (Nat.digits 10 (n ^ 2))[0]! < 10 := by
      rcases hd : Nat.digits 10 (n ^ 2) with _ | ⟨d0, tl⟩
      · simp [hd] at h4
      · simp only [List.getElem!_eq_getElem?_getD, List.getElem?_cons_zero, Option.getD_some]
        exact Nat.digits_lt_base (by norm_num) (by rw [hd]; simp)
    have h80 : ((n % 80) * (n % 80)) % 80 = (1111 * (Nat.digits 10 (n ^ 2))[0]!) % 80 := by
      have hsq : (n ^ 2) % 80 = ((n % 80) * (n % 80)) % 80 := by
        rw [sq, Nat.mul_mod]
      rw [← hsq]
      have h10000 : (n ^ 2) % 80 = ((n ^ 2) % 10000) % 80 := by
        have hdvd : 80 ∣ 10000 := by decide
        exact (Nat.mod_mod_of_dvd (n ^ 2) hdvd).symm
      rw [h10000, hmod]
    exact no_four_equal_sq_digits ⟨n % 80, Nat.mod_lt n (by decide)⟩
      ⟨(Nat.digits 10 (n ^ 2))[0]!, hd_lt⟩ hn0 h80
  · exact ⟨38, by norm_num⟩
  · exact hL1444
  · exact hd0_1444
  · intro n ⟨hn0, hLn⟩
    by_contra hlt_1444
    push_neg at hlt_1444
    have hn_lt : n < 38 := by nlinarith
    obtain ⟨hle, hlt, _⟩ := hL (n ^ 2)
    have h3 : 3 ≤ (Nat.digits 10 (n ^ 2)).length := by omega
    have hmod := digits_10_mod_1000 (n ^ 2) h3 (hlt 1 (by omega)) (hlt 2 (by omega))
    have hd0_mod10 : (Nat.digits 10 (n ^ 2))[0]! = n ^ 2 % 10 := by
      have hof : Nat.ofDigits 10 (Nat.digits 10 (n ^ 2)) = n ^ 2 := Nat.ofDigits_digits 10 (n ^ 2)
      rcases hd : Nat.digits 10 (n ^ 2) with _ | ⟨d0, tl⟩
      · simp [hd] at h3
      · rw [hd] at hof
        simp only [List.getElem!_eq_getElem?_getD, List.getElem?_cons_zero, Option.getD_some]
        simp only [Nat.ofDigits_cons] at hof
        have hd0_lt : d0 < 10 := Nat.digits_lt_base (by norm_num) (by rw [hd]; simp)
        omega
    have hge100 : 100 ≤ n ^ 2 := by
      by_contra hsm
      push_neg at hsm
      have hlen_lt : (Nat.digits 10 (n ^ 2)).length < 3 := by
        by_cases hz : n ^ 2 = 0
        · simp [hz]
        · rw [Nat.digits_len 10 (n ^ 2) (by norm_num) hz]
          have hlog : Nat.log 10 (n ^ 2) < 2 := Nat.log_lt_of_lt_pow hz (by norm_num; omega)
          omega
      omega
    rw [hd0_mod10] at hn0 hmod
    exact no_small_three_equal_sq ⟨n, hn_lt⟩ ⟨hge100, hn0, hmod⟩
