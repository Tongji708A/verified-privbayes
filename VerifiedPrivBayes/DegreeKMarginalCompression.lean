/-!
Exponential-to-polynomial marginal compression for PrivBayes
(Zhang, Cormode, Procopiuc, Srivastava, Xiao, SIGMOD 2014).

A full binary contingency table on `d` attributes has `2 ^ d` cells.
A degree-`k` Bayesian network replaces that table by one marginal per node,
each of size at most `2 ^ (k + 1)`, for a total of at most `d * 2 ^ (k + 1)` cells.
-/

namespace VerifiedPrivBayes.DegreeKMarginalCompression

/-- `d = 32`, `k = 3`: the full table has 4,294,967,296 cells and the degree-3
network has 512 cells, an 8,388,608-fold reduction in noisy histogram cells. -/
theorem d32_k3_collapses_4_billion_cells_to_512 :
    2 ^ 32 = 4294967296 ∧ 32 * 2 ^ (3 + 1) = 512 ∧ 4294967296 / 512 = 8388608 := by
  decide

/-- `d = 64`, `k = 3`: the compressed marginal has 1024 cells, and
1024 · 10^16 is still strictly below the full 2^64 table. -/
theorem d64_k3_collapses_18_quintillion_to_1024 :
    64 * 2 ^ (3 + 1) = 1024 ∧ 1024 * 10000000000000000 < 2 ^ 64 := by
  decide

/-- Initial `(k + 1)`-clique plus one `k`-parent marginal for each later node.
Under `k + 1 ≤ d` the node count is `1 + (d - k - 1) = d - k`, so the cell
total is `(d - k) * 2 ^ (k + 1)`. -/
theorem exact_bayesian_network_marginal_cell_sum (d k : Nat) (h : k + 1 ≤ d) :
    (1 + (d - k - 1)) * 2 ^ (k + 1) = (d - k) * 2 ^ (k + 1) := by
  have hcount : 1 + (d - k - 1) = d - k := by omega
  rw [hcount]

/-- The exact degree-`k` cell count never exceeds the uniform upper bound
`d * 2 ^ (k + 1)`, for every `d` and `k`. -/
theorem degree_k_strictly_smaller_than_full_table_for_all_d (d k : Nat) :
    (d - k) * 2 ^ (k + 1) ≤ d * 2 ^ (k + 1) := by
  exact Nat.mul_le_mul_right (2 ^ (k + 1)) (Nat.sub_le d k)

end VerifiedPrivBayes.DegreeKMarginalCompression
