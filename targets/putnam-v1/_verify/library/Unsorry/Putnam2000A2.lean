import Mathlib

open Topology Filter

theorem putnam_2000_a2 :
  ∀ n : ℕ,
    ∃ N : ℤ,
      ∃ i : Fin 6 → ℕ,
        N > n ∧
        N = (i 0)^2 + (i 1)^2 ∧
        N + 1 = (i 2)^2 + (i 3)^2 ∧
        N + 2 = (i 4)^2 + (i 5)^2 := by
  intro n
  let k := 2*n^2 + 6*n + 3
  refine ⟨((k : ℤ) + 1)^2, ![k+1, 0, k+1, 1, k, 2*n+3], ?_, ?_, ?_, ?_⟩
  · have h : (n : ℤ) < (k : ℤ) + 1 := by exact_mod_cast (show n < k + 1 by unfold k; omega)
    nlinarith
  · simp
  · simp
  · simp [k]
    ring
