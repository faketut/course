// CS370 — Numerical Linear Algebra, Lectures 17–20 (transcription of handwritten notes)
// Sources:
//   notes_NLA_Lecture_17.pdf (5 pp) — LU Factorization with Pivoting; FLOP counts; factoring via matrix multiplication
//   Notes_NLA_Lecture_18.pdf (2 pp) — Conditioning: perturbing b; perturbing A
//   Notes_NLA_Lecture_19.pdf (2 pp) — Google Matrix Example; Exploiting Sparsity in M
//   Notes_NLA_Lecture_20.pdf (4 pp) — Eigenvalue Problem (review); Markov matrices; PageRank Convergence
// Transcription note: in the Google Matrix example (Lecture 19), the handwritten
// matrices show the middle entries of columns 1 and 4 as a long vertical arrow.
// Those are the "dead-end" columns: all 0 in P, all 1/6 in (P + (1/R) e d^T) and in M.
// The values are written out in full below; they follow from d = (1, 0, 0, 1, 0, 0)^T
// and are confirmed by the column sums and by the Result matrix M.
#set document(title: "CS370 — Numerical Linear Algebra, Lectures 17–20")
#set page(paper: "us-letter", margin: (x: 0.9in, y: 0.85in), footer: context align(center)[#counter(page).display()])
#set text(size: 10.5pt, font: "New Computer Modern")
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none)

= Lecture 17: LU Factorization with Pivoting

== LU factorization with pivoting: worked example

Find $P A = L U$ factorization of:
$ mat(1, 4, 5; -2, 3, 3; 3, 0, 6) $

Initialize
$ P = mat(1, 0, 0; 0, 1, 0; 0, 0, 1) $

$ mat(1, 4, 5; -2, 3, 3; 3, 0, 6) $

Swap $R_1$ and $R_3$:
$ mat(3, 0, 6; -2, 3, 3; 1, 4, 5) $

with
$ P = mat(0, 0, 1; 0, 1, 0; 1, 0, 0) $

Then $R_2 := R_2 - (-2/3) R_1$, $R_3 := R_3 - (1/3) R_1$, giving
$ mat(3, 0, 6; -2/3, 3, 7; 1/3, 4, 3) $

Where the entries $-2/3$ and $1/3$ in the first column are the multipliers.

Swap $R_2$ with $R_3$:
$ mat(3, 0, 6; 1/3, 4, 3; -2/3, 3, 7) $

With
$ P = mat(0, 0, 1; 1, 0, 0; 0, 1, 0) $
Notice the factors swapped too!

Then $R_3 := R_3 - (3/4) R_2$, giving
$ mat(3, 0, 6; 1/3, 4, 3; -2/3, 3/4, 19/4) $

So
$ L = mat(1, 0, 0; 1/3, 1, 0; -2/3, 3/4, 1) quad
  U = mat(3, 0, 6; 0, 4, 3; 0, 0, 19/4) quad
  P = mat(0, 0, 1; 1, 0, 0; 0, 1, 0) $

Verify $P A = L U$ to sanity check.

Then to solve $A x = b$, do

1. Compute $b' = P b$ (multiply to permute $b$)
2. Solve $L z = b'$ (forward solve)
3. Solve $U x = z$ (backward solve)

== Triangular solves with $P A = L U$ factorization

Using our $P A = L U$ factorization, solve $A x = b$ for:
$ b = vec(4, 1, -3) $

1) Compute $b' = P b$:
$ P b = mat(0, 0, 1; 1, 0, 0; 0, 1, 0) vec(4, 1, -3) = vec(-3, 4, 1) = b' $

2) Solve $L z = b'$:
$ mat(1, 0, 0; 1/3, 1, 0; -2/3, 3/4, 1) z = vec(-3, 4, 1) arrow.r.double
  z_1 = -3, quad
  z_2 = 4 - 1/3 (-3) = 5, quad
  z_3 = 1 - 3/4 (5) + 2/3 (-3) = -19/4 $

3) Solve $U x = z$:
$ mat(3, 0, 6; 0, 4, 3; 0, 0, 19/4) x = vec(-3, 5, -19/4) arrow.r.double
  x = vec(1, 2, -1) $

== FLOP count for LU factorization

$ sum_(k=1)^n sum_(i=k+1)^n (1 + sum_(j=k+1)^n 2)
  = sum_(k=1)^n sum_(i=k+1)^n (1 + 2 (n - (k+1) + 1)) $

$ = sum_(k=1)^n sum_(i=k+1)^n (2n - 2k + 1) $

$ = sum_(k=1)^n (n - k) (2n - 2k + 1) $

$ = sum_(k=1)^n (2k^2 + k(-4n - 1) + (2n^2 + n)) $

$ = 2 ((n (n+1) (2n+1)) / 6) + (-4n - 1) ((n (n+1)) / 2) + n (2n^2 + n) $

$ = (2n^3)/3 + n^2 + n/3 - 2n^3 - (5n^2)/2 - n/2 + 2n^3 + n^2 $
(the two $2n^3$ terms cancel)

$ = (2n^3)/3 - n^2/2 - n/6 $

$ = (2n^3)/3 + O(n^2) " FLOPs" $

Identities used:
$ sum_(k=1)^n k = (n (n+1)) / 2, quad
  sum_(k=1)^n k^2 = (n (n+1) (2n+1)) / 6 $

== FLOP count for backward solve

$ sum_(i=1)^n (1 + sum_(j=i+1)^n 2)
  = (sum_(i=1)^n 1) + 2 sum_(i=1)^n (n - (i+1) + 1) $

$ = n + 2 [(sum_(i=1)^n n) - (sum_(i=1)^n i)] $

$ = n + 2n^2 - 2 sum_(i=1)^n i $

$ = n + 2n^2 - 2 ((n) (n+1)) / 2 $

$ = n^2 " FLOPs" $

== Factoring using matrix multiplication

Factoring $ mat(1, 1, 1; 1, -2, 2; 1, 2, -1) $ using matrix multiplication.

$R_2 := R_2 - (1) R_1$

$ (M^((1)))^(-1) = mat(1, 0, 0; 1, 1, 0; 0, 0, 1) $

$ M^((1)) dot A = mat(1, 0, 0; -1, 1, 0; 0, 0, 1) mat(1, 1, 1; 1, -2, 2; 1, 2, -1)
  = mat(1, 1, 1; 0, -3, 1; 1, 2, -1) $

$R_3 := R_3 - (1) R_1$

$ (M^((2)))^(-1) = mat(1, 0, 0; 0, 1, 0; 1, 0, 1) $

$ M^((2)) dot M^((1)) dot A = mat(1, 0, 0; 0, 1, 0; -1, 0, 1) mat(1, 1, 1; 0, -3, 1; 1, 2, -1)
  = mat(1, 1, 1; 0, -3, 1; 0, 1, -2) $

$R_3 := R_3 - (-1/3) R_2$

$ (M^((3)))^(-1) = mat(1, 0, 0; 0, 1, 0; 0, -1/3, 1) $

$ M^((3)) dot M^((2)) dot M^((1)) A
  = mat(1, 0, 0; 0, 1, 0; 0, 1/3, 1) mat(1, 1, 1; 0, -3, 1; 0, 1, -2)
  = mat(1, 1, 1; 0, -3, 1; 0, 0, -5/3) = U $

Therefore, since $A = L U$,
$ L = (M^((1)))^(-1) (M^((2)))^(-1) (M^((3)))^(-1)
  = mat(1, 0, 0; 1, 1, 0; 1, -1/3, 1) $

= Lecture 18: Conditioning

== Conditioning — Perturbing $b$

Given an equation $A x = b$, perturb $b$ by $Delta b$. Then:
$ A (x + Delta x) = b + Delta b $

Subtracting off $A x = b$ gives
$ A Delta x = Delta b quad "or" quad Delta x = A^(-1) Delta b $

We want to find the relative change in $x$ given a relative change in $b$. The relative change in $x$ is
$ (norm(Delta x)) / (norm(x)) $

and the relative change in $b$ is
$ (norm(Delta b)) / (norm(b)) $

Apply norm rules to $A x = b$:
$ norm(b) = norm(A x) <= norm(A) dot norm(x) quad "or" quad
  (norm(A)) / (norm(b)) >= 1 / (norm(x)) $ ①

and also on $Delta x = A^(-1) Delta b$ to get
$ norm(Delta x) <= norm(A^(-1)) dot norm(Delta b) $ ②

Combining ① and ② by multiplication we find
$ norm(Delta x) dot 1 / (norm(x)) <= (norm(A^(-1)) dot norm(Delta b)) ((norm(A)) / (norm(b))) $

or
$ (norm(Delta x)) / (norm(x)) <= (norm(A^(-1)) dot norm(A)) dot (norm(Delta b)) / (norm(b)) $

Here $K = norm(A) dot norm(A^(-1))$ is the factor in parentheses above.

The *condition number* $K$ bounds the relative change in $x$ due to relative change in $b$.

== Conditioning — Perturbing $A$

Consider perturbing $A$ instead.
$ (A + Delta A) (x + Delta x) = b $
$ A x + A (Delta x) + (Delta A) x + (Delta A) (Delta x) = b $

Subtract off $A x = b$ and rearrange:
$ A (Delta x) = - (Delta A) (x + Delta x) $
$ Delta x = - A^(-1) (Delta A) (x + Delta x) $

Take norms:
$ norm(Delta x) <= norm(A^(-1)) norm(Delta A) norm(x + Delta x) $

Multiply by $1 = (norm(A)) / (norm(A))$ and take $x$ terms to LHS:
$ (norm(Delta x)) / (norm(x + Delta x)) <= norm(A) dot norm(A^(-1)) dot (norm(Delta A)) / (norm(A)) $

Here the factor $norm(A) dot norm(A^(-1))$ is $K$.

Again, condition number yields a bound on relative change in $x$.

= Lecture 19: Google Matrix

== Google Matrix Example

$ P = mat(0, 0, 1/4, 0, 0, 1/4; 0, 0, 1/4, 0, 0, 0; 0, 0, 0, 0, 0, 1/4; 0, 1/2, 1/4, 0, 1/2, 1/4; 0, 1/2, 0, 0, 0, 1/4; 0, 0, 1/4, 0, 1/2, 0) $

$ d = vec(1, 0, 0, 1, 0, 0) quad e = vec(1, 1, 1, 1, 1, 1) $

$R = 6 quad alpha = 1/2$

$ M = alpha (P + 1/R e d^T) + (1 - alpha) 1/R e e^T $

$ alpha (P + 1/R e d^T) = 0.5 mat(1/6, 0, 1/4, 1/6, 0, 1/4; 1/6, 0, 1/4, 1/6, 0, 0; 1/6, 0, 0, 1/6, 0, 1/4; 1/6, 1/2, 1/4, 1/6, 1/2, 1/4; 1/6, 1/2, 0, 1/6, 0, 1/4; 1/6, 0, 1/4, 1/6, 1/2, 0) $

$ ((1 - alpha) / R) e e^T = 1/2 dot 1/6 dot mat(1, dots.c, 1; dots.v, dots.down, dots.v; 1, dots.c, 1) $

That is, $1/12$ everywhere.

Result:
$ M = mat(1/6, 1/12, 5/24, 1/6, 1/12, 5/24; 1/6, 1/12, 5/24, 1/6, 1/12, 1/12; 1/6, 1/12, 1/12, 1/6, 1/12, 5/24; 1/6, 1/3, 5/24, 1/6, 1/3, 5/24; 1/6, 1/3, 1/12, 1/6, 1/12, 5/24; 1/6, 1/12, 5/24, 1/6, 1/3, 1/12) $

Observe that each column sums to 1.

== Exploiting Sparsity in $M$

We have
$ M = alpha (P + 1/R e d^T) + ((1 - alpha) / R) e e^T $

Here $P$ is sparse (not all pages are linked together),
$(1/R) e d^T$ is dense in "dead end" columns, and
$((1 - alpha) / R) e e^T$ is fully dense.

Consider computing
$ M p_n = alpha P p_n + alpha / R e d^T p_n + ((1 - alpha) / R) e e^T p_n $
with the three terms labelled ①, ②, ③ respectively.

Output $p_(n+1)$ is a vector and a sum of 3 vectors:

- ① is a sparse matrix-vector multiply. It can be computed efficiently.
- ③ involves $e e^T p_n = e (e^T p_n)$ which requires the "dot-product" $e^T p_n$.
  This value is 1, since $p_n$ is a probability vector.
  Therefore we can simply add $((1 - alpha) / R) e$ for ③.
- ② is similar: compute $alpha / R (d^T p_n) e$ where $d^T p_n$ is a dot product again (scalar).

So $p_(n+1) = M p_n =$ ① $+$ ② $+$ ③, with no dense matrix-vector multiplication to compute it.
Therefore we do not need to actually build $M$ explicitly!

= Lecture 20: Eigenvalues, Markov Matrices, and PageRank Convergence

== Eigenvalue Problem (review)

Find eigenvector/values for:
$ Q = mat(2, 2; 5, -1) $

To find eigenvalues, solve $det(lambda I - Q) = 0$ for $lambda$.

$ det mat(lambda - 2, -2; -5, lambda + 1) = (lambda - 2)(lambda + 1) - (-2)(-5) = lambda^2 - lambda - 12 = 0 $

Factor as $(lambda - 4)(lambda + 3) = 0$ so roots are $lambda_1 = 4$, $lambda_2 = -3$.

To find corresponding eigenvectors, plug back in $lambda$:
Since $Q x = lambda x$, we have:
$ mat(2, 2; 5, -1) vec(x_1, x_2) = vec(4 x_1, 4 x_2) $

First row says $2 x_1 + 2 x_2 = 4 x_1$ or $x_1 = x_2$. (Second row gives the same condition.)

Therefore any vector $ arrow(u)_1 = c_1 vec(1, 1) $ for arbitrary nonzero scalar $c_1$ is an eigenvector for $lambda_1 = 4$.

Likewise you can show that
$ arrow(u)_2 = c_2 vec(2, -5) $ for nonzero scalar $c_2$ is the other eigenvector.

== Markov matrices $Q$ satisfy $|lambda_i| <= 1$

First show $|lambda_i| <= 1$ for $Q^T$ instead.

Let $lambda$ and $arrow(x)$ be an eigenvalue/vector pair for $Q^T$.
Therefore
$ Q^T arrow(x) = lambda arrow(x) $

Let $k$ be the index of the largest magnitude entry of $arrow(x)$. So $|x_j| <= |x_k|$ for all $j$.

We have that
$ (Q^T arrow(x))_k = sum_(j=1)^n Q_(j k) x_j = lambda x_k $

Consider
$ |lambda x_k| = |lambda| |x_k| = |sum_(j=1)^n Q_(j k) x_j| $
$ <= sum_(j=1)^n Q_(j k) |x_j| $ (use triangle inequality and $Q$'s entries being non-negative)
$ <= sum_(j=1)^n Q_(j k) |x_k| $ since $|x_j| <= |x_k|$
$ <= |x_k| sum_(j=1)^n Q_(j k) = |x_k| dot 1 $ since column sums of $Q$ are each 1.

Thus $|lambda| |x_k| <= |x_k|$ or $|lambda| <= 1$ for $Q^T$.
This must also be true for $Q$ as well, since they have the same eigenvalues.

== PageRank Convergence

If $M$ is a positive Markov matrix, PageRank converges to a unique vector $p^oo$ for initial probability vector $p^0$.

Let $arrow(x)_ell$ be the corresponding eigenvector for $lambda_ell$ for all $ell$.
Assume we can write $p^0$ as a linear combination of eigenvectors $arrow(x)_ell$.
Then, for scalars $c_ell$:
$ p^0 = sum_ell c_ell arrow(x)_ell $

Assume eigenvalues are sorted, so $|lambda_1| > |lambda_2| >= |lambda_3|$ etc.
Then $arrow(x)_1$ corresponds to $lambda_1$.

PageRank computes
$ (M)^k p^0 = (M)^k sum_(ell=1)^R c_ell arrow(x)_ell = sum_(ell=1)^R (M)^k c_ell arrow(x)_ell $
$ = sum_(ell=1)^R lambda_ell^k c_ell arrow(x)_ell $ since $arrow(x)_ell$ are eigenvectors, $M arrow(x)_ell = lambda_ell arrow(x)_ell$
$ = c_1 arrow(x)_1 + sum_(ell=2)^R lambda_ell^k c_ell arrow(x)_ell $

Theorem 7.8 said that $|lambda_ell| < 1$ for $ell > 1$ since $lambda_1 = 1$ was unique.
Hence $lim_(k -> oo) lambda_ell^k = 0$ for $ell > 1$.

Therefore
$ p^oo = lim_(k -> oo) (M)^k p^0 = c_1 arrow(x)_1 $

Other vector components are scaled towards 0.

If we start with a different vector $q^0 = sum_ell b_ell arrow(x)_ell$, then $q^oo = b_1 arrow(x)_1$.

Since $q^oo$ and $p^oo$ are probability vectors, both sum to 1.

Then $ sum_(i=1)^R b_1 x_1(i) = sum_(i=1)^R c_1 x_1(i) = 1 $

Therefore $ b_1 sum_(i=1)^R x_1(i) = c_1 sum_(i=1)^R x_1(i) $

$ b_1 = c_1 $

Therefore
$ p^oo = q^oo $

So PageRank converges to a unique vector.
