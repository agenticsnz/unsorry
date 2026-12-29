import Mathlib

open Set Real Filter Topology Polynomial

private def posIndex (n : ℕ) : ℕ+ := ⟨n + 1, Nat.succ_pos _⟩

private lemma shift_rec (P : ℕ+ → ℝ[X])
    (ho : ∀ n, P (2 * n + 1) = P (2 * n) + C ((n : ℝ) + 1) * X * P (2 * n - 1))
    (he : ∀ n, P (2 * n + 2) = P (2 * n + 1) + C ((n : ℝ) + 1) * X * P (2 * n))
    (n : ℕ) :
    ∃ c : ℝ, ((n : ℝ) + 2) / 2 ≤ c ∧
      P (posIndex (n + 2)) = P (posIndex (n + 1)) + C c * X * P (posIndex n) := by
  rcases Nat.even_or_odd n with ⟨k, rfl⟩ | ⟨k, rfl⟩
  · let t := posIndex k
    have ha : posIndex (k + k + 2) = 2 * t + 1 :=
      PNat.eq (by change k + k + 2 + 1 = 2 * (k + 1) + 1; omega)
    have hb : posIndex (k + k + 1) = 2 * t :=
      PNat.eq (by change k + k + 1 + 1 = 2 * (k + 1); omega)
    have hc : posIndex (k + k) = 2 * t - 1 := by
      apply PNat.eq
      rw [PNat.sub_coe, if_pos (show (1 : ℕ+) < 2 * t by change 1 < 2 * (k + 1); omega)]
      change k + k + 1 = 2 * (k + 1) - 1
      omega
    refine ⟨(t : ℝ) + 1, ?_, ?_⟩
    · change _ ≤ ((k + 1 : ℕ) : ℝ) + 1
      push_cast
      linarith
    · rw [ha, hb, hc, ho]
  · let t := posIndex k
    have ha : posIndex (2 * k + 1 + 2) = 2 * t + 2 :=
      PNat.eq (by change 2 * k + 1 + 2 + 1 = 2 * (k + 1) + 2; omega)
    have hb : posIndex (2 * k + 1 + 1) = 2 * t + 1 :=
      PNat.eq (by change 2 * k + 1 + 1 + 1 = 2 * (k + 1) + 1; omega)
    have hc : posIndex (2 * k + 1) = 2 * t :=
      PNat.eq (by change 2 * k + 1 + 1 = 2 * (k + 1); omega)
    refine ⟨(t : ℝ) + 1, ?_, ?_⟩
    · change _ ≤ ((k + 1 : ℕ) : ℝ) + 1
      push_cast
      linarith
    · rw [ha, hb, hc, he]

theorem putnam_1978_b3 (P : ℕ+ → Polynomial ℝ)
(hP1 : P 1 = 1 + X)
(hP2 : P 2 = 1 + 2 * X)
(hPodd : ∀ n, P (2 * n + 1) = P (2 * n) + C ((n : ℝ) + 1) * X * P (2 * n - 1))
(hPeven : ∀ n, P (2 * n + 2) = P (2 * n + 1) + C ((n : ℝ) + 1) * X * P (2 * n))
(a : ℕ+ → ℝ)
(haroot : ∀ n, (P n).eval (a n) = 0)
(haub : ∀ n, ∀ x, (P n).eval x = 0 → x ≤ a n)
: (StrictMono a ∧ Tendsto a atTop (𝓝 0)) := by
  let Q (n : ℕ) := P (posIndex n)
  let b (n : ℕ) := a (posIndex n)
  have q0 : Q 0 = 1 + X := hP1
  have q1 : Q 1 = 1 + 2 * X := hP2
  have root (n : ℕ) : (Q n).eval (b n) = 0 := haroot _
  have recQ (n : ℕ) : ∃ c : ℝ, ((n : ℝ) + 2) / 2 ≤ c ∧
      ∀ x : ℝ, (Q (n + 2)).eval x = (Q (n + 1)).eval x + c * x * (Q n).eval x := by
    obtain ⟨c, hc, hh⟩ := shift_rec P hPodd hPeven n
    refine ⟨c, hc, fun x => ?_⟩
    simp only [Q, hh, eval_add, eval_mul, eval_X, eval_C]
  have pos (n : ℕ) (x : ℝ) (hx : 0 ≤ x) : 0 < (Q n).eval x := by
    induction n using Nat.twoStepInduction with
    | zero => rw [q0, eval_add, eval_one, eval_X]; linarith
    | one => rw [q1, eval_add, eval_one, eval_mul, eval_ofNat, eval_X]; linarith
    | more n hn hn1 =>
      obtain ⟨c, hc, e⟩ := recQ n
      rw [e]
      have hc' : 0 < c := by linarith [(Nat.cast_nonneg (α := ℝ) n)]
      positivity
  have neg (n : ℕ) : b n < 0 := by
    by_contra! h
    exact (pos n _ h).ne' (root n)
  have above (n : ℕ) (x : ℝ) (h : b n < x) : 0 < (Q n).eval x := by
    rcases le_total 0 x with h0 | h0
    · exact pos n x h0
    by_contra! hx
    obtain ⟨y, hy, he⟩ := intermediate_value_Icc h0 (Q n).continuous.continuousOn
      (show (0 : ℝ) ∈ Icc ((Q n).eval x) ((Q n).eval 0) from ⟨hx, (pos n 0 le_rfl).le⟩)
    exact (not_lt_of_ge (haub (posIndex n) y he)) (h.trans_le hy.1)
  have inc : StrictMono b := by
    apply strictMono_nat_of_lt_succ
    intro n
    induction n with
    | zero =>
      have h := root 0
      have k := root 1
      rw [q0, eval_add, eval_one, eval_X] at h
      rw [q1, eval_add, eval_one, eval_mul, eval_ofNat, eval_X] at k
      linarith
    | succ n ih =>
      obtain ⟨c, hc, e⟩ := recQ n
      have hc' : 0 < c := by linarith [(Nat.cast_nonneg (α := ℝ) n)]
      have h : (Q (n + 2)).eval (b (n + 1)) < 0 := by
        rw [e, root, zero_add]
        exact mul_neg_of_neg_of_pos (mul_neg_of_pos_of_neg hc' (neg _)) (above _ _ ih)
      rcases lt_trichotomy (b (n + 1)) (b (n + 2)) with hl | he | hg
      · exact hl
      · rw [he, root] at h
        exact (lt_irrefl _ h).elim
      · exact (not_lt_of_ge (above _ _ hg).le h).elim
  have idx (i : ℕ+) : posIndex (i.val - 1) = i :=
    PNat.eq (Nat.sub_add_cancel i.property)
  have mono : StrictMono a := by
    intro i j hij
    have h := (PNat.coe_lt_coe i j).mpr hij
    have hi := i.property
    have he : i.val - 1 < j.val - 1 := Nat.sub_lt_sub_right hi h
    have hab := inc he
    simpa only [b, idx] using hab
  refine ⟨mono, tendsto_order.mpr ⟨?_, ?_⟩⟩
  · intro r hr
    have ex : ∃ n, r < b n := by
      by_contra! h
      let x := r / 2
      have hx : x < 0 := by unfold x; linarith
      have hp (n : ℕ) : 0 < (Q n).eval x :=
        above n x (by unfold x; linarith [h n])
      have dec (n : ℕ) : (Q (n + 1)).eval x ≤ (Q n).eval x := by
        cases n with
        | zero =>
          rw [q1, q0, eval_add, eval_add, eval_one, eval_mul, eval_ofNat, eval_X]
          linarith
        | succ n =>
          obtain ⟨c, hc, e⟩ := recQ n
          rw [e]
          have hc' : 0 < c := by linarith [(Nat.cast_nonneg (α := ℝ) n)]
          exact add_le_of_nonpos_right
            (mul_neg_of_neg_of_pos (mul_neg_of_pos_of_neg hc' hx) (hp n)).le
      obtain ⟨n, hn⟩ := exists_nat_gt (2 / (-x))
      obtain ⟨c, hc, e⟩ := recQ n
      have hh := (div_lt_iff₀ (neg_pos.mpr hx)).mp hn
      have hc' : c * x < -1 := by
        nlinarith [mul_le_mul_of_nonneg_right hc (neg_pos.mpr hx).le]
      have hh' := mul_lt_mul_of_pos_right hc' (hp n)
      have hpos := hp (n + 2)
      rw [e] at hpos
      linarith [dec n]
    obtain ⟨n, hn⟩ := ex
    filter_upwards [eventually_ge_atTop (posIndex n)] with i hi
    exact hn.trans_le (mono.monotone hi)
  · intro r hr
    filter_upwards with i
    have h := neg (i.val - 1)
    simpa only [b, idx] using h.trans hr
