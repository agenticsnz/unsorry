import Mathlib

open Set Nat Polynomial
abbrev putnam_1974_a6_solution : ℕ := 25

theorem putnam_1974_a6 (hdivnallx : Polynomial ℤ → Prop)
(hdivnallx_def : hdivnallx = fun f => Monic f ∧ (∀ x : ℤ, (10^6 : ℤ) ∣ f.eval x))
: sInf {d : ℕ | ∃ f : Polynomial ℤ, hdivnallx f ∧ d = f.natDegree} = putnam_1974_a6_solution := by
  let T := {d : ℕ | ∃ f : Polynomial ℤ, hdivnallx f ∧ d = f.natDegree}
  -- The rising factorial takes values divisible by 25! at all integers.
  have witness : 25 ∈ T := by
    refine ⟨ascPochhammer ℤ 25, ?_, (ascPochhammer_natDegree ℤ 25).symm⟩
    rw [hdivnallx_def]
    refine ⟨monic_ascPochhammer ℤ 25, fun x => ?_⟩
    rw [← Polynomial.ascPochhammer_smeval_eq_eval,
      ← Ring.factorial_nsmul_multichoose_eq_ascPochhammer, nsmul_eq_mul]
    exact dvd_mul_of_dvd_left (by decide : (10:ℤ)^6 ∣ (25! : ℕ)) _
  -- Each forward difference preserves the common divisor. The last one
  -- for a monic polynomial of degree d is the constant d!.
  have bound (d) (hd : d ∈ T) : 25 ≤ d := by
    obtain ⟨f,hf,rfl⟩ := hd
    rw [hdivnallx_def] at hf
    obtain ⟨hm,hd⟩ := hf
    have diff (m : ℕ) (x : ℤ) : (10:ℤ)^6 ∣ (fwdDiff 1)^[m] f.eval x := by
      induction m generalizing x with
      | zero => exact hd x
      | succ m ih =>
        rw [Function.iterate_succ_apply']
        exact dvd_sub (ih (x+1)) (ih x)
    have h := diff f.natDegree 0
    rw [Polynomial.fwdDiff_iter_degree_eq_factorial, hm.leadingCoeff, one_smul] at h
    have e : (10:ℤ)^6 ∣ (f.natDegree.factorial : ℤ) := by simpa using h
    by_contra! hlt
    have g : (f.natDegree.factorial : ℤ) ∣ (24! : ℕ) := by
      exact_mod_cast Nat.factorial_dvd_factorial (show f.natDegree ≤ 24 by omega)
    exact (by decide : ¬(10:ℤ)^6 ∣ (24! : ℕ)) (e.trans g)
  exact le_antisymm (Nat.sInf_le witness) (bound _ (Nat.sInf_mem ⟨25,witness⟩))
