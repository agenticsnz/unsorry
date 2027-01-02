import Mathlib

open RingHom Set Nat Filter Topology
abbrev putnam_1977_b3_solution : Prop := False

theorem putnam_1977_b3 (P balanced: ℝ × ℝ × ℝ → Prop)
(B : ℝ × ℝ × ℝ → ℝ × ℝ × ℝ)
(hP : P = fun (a, b, c) => Irrational a ∧ Irrational b ∧ Irrational c ∧ a > 0 ∧ b > 0 ∧ c > 0 ∧ a + b + c = 1)
(hbalanced : balanced = fun (a, b, c) => a < 1/2 ∧ b < 1/2 ∧ c < 1/2)
(hB : B = fun (a, b, c) => (ite (a > 1/2) (2*a - 1) (2*a), ite (b > 1/2) (2*b - 1) (2*b), ite (c > 1/2) (2*c - 1) (2*c)))
: (∀ t : ℝ × ℝ × ℝ, P t → ∃ n : ℕ, balanced (B^[n] t)) ↔ putnam_1977_b3_solution := by
  -- Give each binary digit to one of three coordinates. Constant runs
  -- between consecutive squares make the gaps in every coordinate unbounded.
  let c (k : ℕ) := k.sqrt % 3
  let w (m : ℕ) := (1/2:ℝ)^m / 2
  have hw : HasSum w 1 := by
    have h := (hasSum_geometric_of_lt_one (by norm_num : (0:ℝ) ≤ 1/2)
      (by norm_num : (1/2:ℝ) < 1)).div_const 2
    norm_num at h
    exact h
  let u (k i m : ℕ) := if c (k+m) = i then w m else 0
  let x (k i : ℕ) := ∑' m, u k i m
  have nn (k i m) : 0 ≤ u k i m := by
    unfold u w
    split <;> positivity
  have sm (k i) : Summable (u k i) :=
    Summable.of_nonneg_of_le (nn k i) (fun m => by unfold u w; split <;> first | exact le_rfl | positivity)
      hw.summable
  have pos (k i : ℕ) (hi : i < 3) : 0 < x k i := by
    let l := 3*(k+1)+i
    have h : k ≤ l^2 := by
      have : k+1 ≤ l := by unfold l; omega
      nlinarith
    have label : c (k+(l^2-k)) = i := by
      rw [Nat.add_sub_of_le h]
      unfold c
      rw [Nat.sqrt_eq']
      unfold l
      omega
    refine lt_of_lt_of_le ?_ ((sm k i).le_tsum (l^2-k) (fun j _ => nn k i j))
    unfold u
    rw [if_pos label]
    unfold w
    positivity
  have total (k) : x k 0 + x k 1 + x k 2 = 1 := by
    unfold x
    rw [← (sm k 0).tsum_add (sm k 1), ← ((sm k 0).add (sm k 1)).tsum_add (sm k 2)]
    refine Eq.trans (tsum_congr ?_) hw.tsum_eq
    intro m
    have h : c (k+m) < 3 := Nat.mod_lt _ (by decide)
    have : c (k+m) = 0 ∨ c (k+m) = 1 ∨ c (k+m) = 2 := by omega
    rcases this with e|e|e <;> simp [u,e]
  have lt (k i : ℕ) (hi : i < 3) : x k i < 1 := by
    have e := total k
    have p := pos k 0 (by decide)
    have q := pos k 1 (by decide)
    have r := pos k 2 (by decide)
    interval_cases i <;> linarith
  have shift (k i) : x (k+1) i = 2*x k i - if c k = i then 1 else 0 := by
    have eq (m) : u k i (m+1) = u (k+1) i m / 2 := by
      unfold u
      rw [show k+(m+1)=k+1+m by omega]
      split <;> simp [w,pow_succ]
      ring
    unfold x
    rw [(sm k i).tsum_eq_zero_add, show (fun m => u k i (m+1)) = _ from funext eq,
      tsum_div_const]
    by_cases e : c k = i <;> simp [u,w,e] <;> ring
  have irr (i : ℕ) (hi : i < 3) : Irrational (x 0 i) := by
    rintro ⟨q,hq⟩
    have hd : (0:ℝ) < q.den := by exact_mod_cast q.den_pos
    have grid (k) : ∃ a : ℤ, x k i * q.den = a := by
      induction k with
      | zero =>
        exact ⟨q.num, by rw [← hq, Rat.cast_def, div_mul_cancel₀ _ hd.ne']⟩
      | succ k ih =>
        obtain ⟨a,ha⟩ := ih
        rw [shift]
        split
        · exact ⟨2*a-q.den, by push_cast; linarith⟩
        · exact ⟨2*a, by push_cast; linarith⟩
    let l := 3*q.den + (i+1)%3
    have gap (m : ℕ) (hm : m < q.den) : c (l^2+m) ≠ i := by
      unfold c
      rw [Nat.sqrt_add_eq' l (by unfold l; omega)]
      unfold l
      omega
    have run (m : ℕ) (hm : m ≤ q.den) : x (l^2+m) i = 2^m * x (l^2) i := by
      induction m with
      | zero => simp
      | succ m ih =>
        rw [← Nat.add_assoc, shift, if_neg (gap m hm), ih (by omega), pow_succ]
        ring
    obtain ⟨a,ha⟩ := grid (l^2)
    have ha0 : (0:ℝ) < a := ha ▸ mul_pos (pos _ i hi) hd
    have ha1 : (1:ℝ) ≤ a := by
      exact_mod_cast (show (1:ℤ) ≤ a from (show (0:ℤ) < a by exact_mod_cast ha0))
    have hpow : (q.den:ℝ) < 2^q.den := by exact_mod_cast (show q.den < 2^q.den from Nat.lt_two_pow_self)
    have e := lt (l^2+q.den) i hi
    rw [run _ le_rfl] at e
    nlinarith [mul_lt_mul_of_pos_right hpow (pos (l^2) i hi)]
  let t (k : ℕ) := (x k 0,x k 1,x k 2)
  have lead (k i) (hi : i < 3) : x k i > 1/2 ↔ c k = i := by
    have h := shift k i
    split at h <;> constructor <;> intro g <;>
      first | assumption | contradiction | linarith [pos (k+1) i hi, lt (k+1) i hi]
  have step (k) : B (t k) = t (k+1) := by
    have e (i) (hi : i < 3) : (if x k i > 1/2 then 2*x k i - 1 else 2*x k i) = x (k+1) i := by
      rw [shift]
      simp only [lead k i hi]
      split <;> simp
    rw [hB]
    exact Prod.ext (e 0 (by decide)) (Prod.ext (e 1 (by decide)) (e 2 (by decide)))
  refine iff_of_false ?_ id
  intro h
  have ht : P (t 0) := by
    rw [hP]
    exact ⟨irr 0 (by decide), irr 1 (by decide), irr 2 (by decide),
      pos 0 0 (by decide),pos 0 1 (by decide),pos 0 2 (by decide),total 0⟩
  obtain ⟨n,hn⟩ := h _ ht
  have it (k) : B^[k] (t 0) = t k := by
    induction k with
    | zero => rfl
    | succ k ih => rw [Function.iterate_succ_apply', ih, step]
  rw [it, hbalanced] at hn
  change x n 0 < 1/2 ∧ x n 1 < 1/2 ∧ x n 2 < 1/2 at hn
  have e : c n < 3 := Nat.mod_lt _ (by decide)
  have : c n = 0 ∨ c n = 1 ∨ c n = 2 := by omega
  rcases this with h|h|h
  · exact (lead n 0 (by decide) |>.mpr h).not_ge hn.1.le
  · exact (lead n 1 (by decide) |>.mpr h).not_ge hn.2.1.le
  · exact (lead n 2 (by decide) |>.mpr h).not_ge hn.2.2.le
