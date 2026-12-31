import Mathlib

open  Real Equiv
noncomputable abbrev putnam_1986_b2_solution : Finset (ℂ × ℂ × ℂ) := {(0, 0, 0), (0, -1, 1), (1, 0, -1), (-1, 1, 0)}

theorem putnam_1986_b2 : ({T : ℂ × ℂ × ℂ | ∃ x y z : ℂ, T = (x - y, y - z, z - x) ∧ x * (x - 1) + 2 * y * z = y * (y - 1) + 2 * z * x ∧ y * (y - 1) + 2 * z * x = z * (z - 1) + 2 * x * y} = putnam_1986_b2_solution) := by
  ext T
  simp only [Set.mem_setOf_eq, putnam_1986_b2_solution, Finset.mem_coe, Finset.mem_insert,
    Finset.mem_singleton]
  constructor
  · rintro ⟨x,y,z,rfl,h₁,h₂⟩
    have hxy : (x-y) * (x+y-1-2*z) = 0 := by linear_combination h₁
    have hyz : (y-z) * (y+z-1-2*x) = 0 := by linear_combination h₂
    have hzx : (z-x) * (z+x-1-2*y) = 0 := by linear_combination -h₁ - h₂
    rcases mul_eq_zero.mp hxy with a | a
    · rcases mul_eq_zero.mp hyz with b | b
      · left
        exact Prod.ext a (Prod.ext b (by linear_combination -a - b))
      · right; left
        exact Prod.ext a (Prod.ext (by linear_combination -b - 2*a)
          (by linear_combination b + a))
    · rcases mul_eq_zero.mp hyz with b | b
      · right; right; left
        exact Prod.ext (by linear_combination a - 2*b) (Prod.ext b
          (by linear_combination -a + b))
      · rcases mul_eq_zero.mp hzx with c | c
        · right; right; right
          exact Prod.ext (by linear_combination -a - 2*c)
            (Prod.ext (by linear_combination a + c) c)
        · have bad : (3 : ℂ) = 0 := by linear_combination -a - b - c
          norm_num at bad
  · rintro (rfl | rfl | rfl | rfl)
    · exact ⟨0,0,0,by norm_num⟩
    · exact ⟨0,0,1,by norm_num⟩
    · exact ⟨1,0,0,by norm_num⟩
    · exact ⟨0,1,0,by norm_num⟩
