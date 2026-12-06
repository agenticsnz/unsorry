import Mathlib

/-!
Goal `brualdi-ch7-7` (Brualdi, Chapter 7, Exercise 7):
For positive integers `m, n` with `d = gcd m n`, `gcd (F_m) (F_n) = F_d`.
Discharged directly by Mathlib's `Nat.fib_gcd`.
-/

theorem brualdi_ch7_7 (m n d : ℕ+) (hmd : d = Nat.gcd m n) :
    Nat.gcd (Nat.fib m) (Nat.fib n) = Nat.fib d := by
  rw [hmd, Nat.fib_gcd]
