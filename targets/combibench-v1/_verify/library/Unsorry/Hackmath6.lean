import Mathlib

theorem hackmath_6 : PMF.binomial (1/2 : NNReal) (by norm_num) 2 1 +
    PMF.binomial (1/2 : NNReal) (by norm_num) 2 2 = ((3 / 4) : ENNReal ) ∧
    PMF.binomial (1/2 : NNReal) (by norm_num) 2 0 +
    PMF.binomial (1/2 : NNReal) (by norm_num) 2 1 = ((3 / 4) : ENNReal ) ∧
    PMF.binomial (1/2 : NNReal) (by norm_num) 2 1 = ((1 / 2) : ENNReal ) := by
  have h : (1 - 1 / 2 : NNReal) = 1 / 2 := by
    exact tsub_eq_of_eq_add (by norm_num)
  norm_num [PMF.binomial_apply, h, Nat.choose,
    show (↑(Fin.last 2 - 0) : ℕ) = 2 by decide,
    show (↑(Fin.last 2 - 1) : ℕ) = 1 by decide,
    show (↑(Fin.last 2 - 2) : ℕ) = 0 by decide]
  refine ⟨?_,?_,?_⟩
  all_goals
    apply (ENNReal.toReal_eq_toReal (by finiteness) (by finiteness)).mp
  · rw [ENNReal.toReal_add (by finiteness) (by finiteness)]
    norm_num
  · rw [ENNReal.toReal_add (by finiteness) (by finiteness)]
    norm_num
  · norm_num
