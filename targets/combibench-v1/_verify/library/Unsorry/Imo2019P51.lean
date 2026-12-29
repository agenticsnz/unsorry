import Mathlib

abbrev Coin := Fin 2
abbrev Coin.H : Coin := 0
abbrev Coin.T : Coin := 1
abbrev CoinConfig (n : ℕ) := Fin n → Coin
def CoinConfig.countH {n : ℕ} (c : CoinConfig n) : ℕ := (List.ofFn c).count .H
def CoinConfig.flip {n : ℕ} (c : CoinConfig n) (k : ℕ) : CoinConfig n :=
  fun i => if i.val + 1 = k then
    match c i with
    | .H => .T
    | .T => .H
  else c i
def CoinConfig.update {n : ℕ} (c : CoinConfig n) : Option (CoinConfig n) :=
  if c.countH = 0 then none else .some <| c.flip c.countH
def CoinConfig.updateMultipleTimes {n : ℕ} (c : CoinConfig n) : ℕ → Option (CoinConfig n)
  | 0 => if c.countH = 0 then none else .some c
  | k+1 => c.updateMultipleTimes k >>= update

private def headSet {n : ℕ} (c : CoinConfig n) : Finset (Fin n) :=
  Finset.univ.filter fun i => c i = Coin.H

private lemma headSet_card {n : ℕ} (c : CoinConfig n) : (headSet c).card = c.countH := by
  unfold CoinConfig.countH headSet
  rw [List.count_eq_countP, List.ofFn_eq_map, List.countP_map, List.countP_eq_length_filter,
    ← List.toFinset_card_of_nodup ((List.nodup_finRange n).filter _),
    List.toFinset_filter, List.toFinset_finRange]
  simp

private lemma headCount_le {n : ℕ} (c : CoinConfig n) : c.countH ≤ n := by
  rw [← headSet_card]
  simpa using Finset.card_le_univ (headSet c)

private def positionSum {n : ℕ} (c : CoinConfig n) : ℕ :=
  ∑ i ∈ headSet c, (i.val + 1)

private def coinEnergy {n : ℕ} (c : CoinConfig n) : ℕ :=
  2 * positionSum c + n ^ 2 - c.countH ^ 2

private lemma energy_drop {n : ℕ} (c : CoinConfig n) (hc : c.countH ≠ 0) :
    coinEnergy (c.flip c.countH) < coinEnergy c := by
  have hcn := headCount_le c
  let i : Fin n := ⟨c.countH - 1, by omega⟩
  have hi : i.val + 1 = c.countH := by dsimp [i]; omega
  let d := c.flip c.countH
  have unchanged (j : Fin n) (h : j ≠ i) : d j = c j := by
    have hj : j.val + 1 ≠ c.countH := by omega
    simp [d, CoinConfig.flip, hj]
  have hdn : d.countH ^ 2 ≤ n ^ 2 := Nat.pow_le_pow_left (headCount_le d) 2
  change coinEnergy d < _
  by_cases h : c i = Coin.H
  · have hmi : i ∈ headSet c := Finset.mem_filter.mpr ⟨Finset.mem_univ _, h⟩
    have he : headSet d = (headSet c).erase i := by
      ext j
      by_cases hji : j = i
      · subst j
        simp [headSet, d, CoinConfig.flip, hi, h, Coin.H, Coin.T]
      · simp [headSet, hji, unchanged j hji]
    have hcard : d.countH + 1 = c.countH := by
      rw [← headSet_card, ← headSet_card c, he]
      exact Finset.card_erase_add_one hmi
    have hsum : positionSum d + c.countH = positionSum c := by
      unfold positionSum
      rw [he, ← hi]
      exact Finset.sum_erase_add _ _ hmi
    unfold coinEnergy
    rw [← hcard] at hsum ⊢
    rw [show (d.countH + 1) ^ 2 = d.countH ^ 2 + 2 * d.countH + 1 by ring]
    omega
  · have ht : c i = Coin.T := by
      exact (show ∀ a : Fin 2, a ≠ Coin.H → a = Coin.T by decide) _ h
    have hmi : i ∉ headSet c := by simp [headSet, h]
    have he : headSet d = insert i (headSet c) := by
      ext j
      by_cases hji : j = i
      · subst j
        simp [headSet, d, CoinConfig.flip, hi, ht, Coin.H, Coin.T]
      · simp [headSet, hji, unchanged j hji]
    have hcard : d.countH = c.countH + 1 := by
      rw [← headSet_card, ← headSet_card c, he, Finset.card_insert_of_notMem hmi]
    have hsum : positionSum d = c.countH + positionSum c := by
      unfold positionSum
      rw [he, Finset.sum_insert hmi, hi]
    unfold coinEnergy
    rw [hcard, show (c.countH + 1) ^ 2 = c.countH ^ 2 + 2 * c.countH + 1 by ring] at hdn ⊢
    omega

theorem imo_2019_p5_1 {n : ℕ} (hn : n > 0) : ∀ (c : CoinConfig n), ∃ N : ℕ, c.updateMultipleTimes N = .none := by
  intro c
  have finish (bound : ℕ) : ∀ (d : CoinConfig n) (k : ℕ), coinEnergy d < bound →
      c.updateMultipleTimes k = some d → ∃ N, c.updateMultipleTimes N = none := by
    induction bound with
    | zero => intro d k he; omega
    | succ b ih =>
      intro d k he hstep
      have step : c.updateMultipleTimes (k + 1) = d.update := by
        rw [CoinConfig.updateMultipleTimes, hstep]
        rfl
      by_cases hd : d.countH = 0
      · exact ⟨k + 1, by rw [step]; simp [CoinConfig.update, hd]⟩
      · refine ih (d.flip d.countH) (k + 1) ?_ ?_
        · have := energy_drop d hd
          omega
        · rw [step]
          simp [CoinConfig.update, hd]
  by_cases hc : c.countH = 0
  · exact ⟨0, by simp [CoinConfig.updateMultipleTimes, hc]⟩
  · exact finish (coinEnergy c + n) c 0 (Nat.lt_add_of_pos_right hn)
      (by simp [CoinConfig.updateMultipleTimes, hc])
