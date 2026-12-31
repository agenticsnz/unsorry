import Mathlib

abbrev putnam_1987_a2_solution : ℕ := 1984

theorem putnam_1987_a2 (seqind seqsize f : ℕ → ℕ)
    (hseqind : seqind 1 = 1 ∧ ∀ i ≥ 2, seqind i = seqind (i - 1) + (Nat.digits 10 (i - 1)).length)
    (hseqsize : ∀ i ≥ 1, ∀ j : Fin ((Nat.digits 10 i).length), seqsize (seqind i + j) = (Nat.digits 10 i).length)
    (hf : ∀ n : ℕ, f n = seqsize (10 ^ n)) :
    f 1987 = putnam_1987_a2_solution := by
  let L : ℕ := 10 ^ 1983
  let U : ℕ := 10 ^ 1984
  let t : ℕ := 10 ^ 1987
  have hl : 1 ≤ L := by decide +kernel
  have hlu : L < U := by decide +kernel
  have step (i : ℕ) (hi : 1 ≤ i) :
      seqind (i + 1) = seqind i + (Nat.digits 10 i).length := by
    simpa using hseqind.2 (i + 1) (by omega)
  have initial (i : ℕ) (hi : 1 ≤ i) (hi' : i ≤ L) : seqind i ≤ 1983 * i := by
    induction i, hi using Nat.le_induction with
    | base => rw [hseqind.1]; decide
    | succ i hi ih =>
      rw [step i hi]
      have h := (Nat.digits_length_le_iff (by decide : 1 < 10) i).mpr
        (show i < 10 ^ 1983 from hi')
      have := ih (by omega)
      omega
  have later (i : ℕ) (hi : L ≤ i) : 1984 * i ≤ seqind i + 1984 * L := by
    induction i, hi using Nat.le_induction with
    | base => omega
    | succ i hi ih =>
      rw [step i (hl.trans hi)]
      have := (Nat.lt_digits_length_iff (by decide : 1 < 10) i).mpr
        (show 10 ^ 1983 ≤ i from hi)
      omega
  have start : seqind L ≤ t := (initial L hl le_rfl).trans (by decide +kernel)
  have stop : t < seqind U := by
    have : t + 1984 * L < 1984 * U := by decide +kernel
    have := this.trans_le (later U hlu.le)
    omega
  -- Take the first starting position strictly past the target.
  have hex : ∃ i : ℕ, L ≤ i ∧ t < seqind i := ⟨U, hlu.le, stop⟩
  let k := Nat.find hex
  have hk : L ≤ k ∧ t < seqind k := Nat.find_spec hex
  have hku : k ≤ U := Nat.find_min' hex ⟨hlu.le, stop⟩
  have hlk : L < k := lt_of_le_of_ne hk.1 (by
    intro e
    exact hk.2.not_ge (e ▸ start))
  let i := k - 1
  have hi : L ≤ i := by unfold i; omega
  have hiu : i < U := by unfold i; omega
  have hie : i + 1 = k := by unfold i; omega
  have before : seqind i ≤ t := le_of_not_gt fun h =>
    Nat.find_min hex (show i < k by omega) ⟨hi, h⟩
  have after : t < seqind i + (Nat.digits 10 i).length := by
    rw [← step i (hl.trans hi), hie]
    exact hk.2
  have hlen : (Nat.digits 10 i).length = 1984 := by
    have ha := (Nat.lt_digits_length_iff (by decide : 1 < 10) i).mpr
      (show 10 ^ 1983 ≤ i from hi)
    have hb := (Nat.digits_length_le_iff (by decide : 1 < 10) i).mpr
      (show i < 10 ^ 1984 from hiu)
    omega
  have ans := hseqsize i (hl.trans hi) ⟨t - seqind i, by omega⟩
  change seqsize (seqind i + (t - seqind i)) = _ at ans
  rw [Nat.add_sub_of_le before, hlen] at ans
  exact (hf 1987).trans ans
