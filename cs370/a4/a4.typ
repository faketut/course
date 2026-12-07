#set document(title: "CS370 Assignment 4")
#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10pt)
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: false)
#set raw(theme: none)

== 1. (10 marks) LU factorization with partial pivoting

#strong[(a)] We compute $P A = L U$ using partial pivoting. At each step, the pivot is the largest-magnitude entry on or below the current diagonal.

$
  A = mat(1, 7, 3; 1/2, 9/4, -1/4; 1/3, 22/3, 0).
$

*Step 1.* In column 1, the entries are $1, 1/2, 1/3$. The largest magnitude is $1$ in row 1, so no swap is needed. The multipliers are
$
  m_(21) = (1/2)/1 = 1/2, quad m_(31) = (1/3)/1 = 1/3.
$
Eliminating column 1 gives
$
  U^((1)) = mat(1, 7, 3; 0, -5/4, -7/4; 0, 5, -1),
  quad
  L^((1)) = mat(1, 0, 0; 1/2, 1, 0; 1/3, 0, 1).
$

*Step 2.* In column 2, the remaining entries are $-5/4$ and $5$. The largest magnitude is $5$ in row 3, so swap rows 2 and 3:
$
  P = mat(1, 0, 0; 0, 0, 1; 0, 1, 0).
$
After the swap, the first-column multipliers in $L$ are also interchanged, and the new multiplier is
$
  m_(32) = (-5/4)/5 = -1/4.
$
Eliminating the new row 3 gives
$
  L = mat(1, 0, 0; 1/3, 1, 0; 1/2, -1/4, 1),
  quad
  U = mat(1, 7, 3; 0, 5, -1; 0, 0, -2).
$
Thus
$
  P A = mat(1, 0, 0; 0, 0, 1; 0, 1, 0) mat(1, 7, 3; 1/2, 9/4, -1/4; 1/3, 22/3, 0)
  = mat(1, 7, 3; 1/3, 22/3, 0; 1/2, 9/4, -1/4) = L U.
$

#strong[(b)] To solve $A x = b$, use $P A = L U$, so $L U x = P b$. With
$
  b = vec(3, 15/4, 8),
  quad
  P b = vec(3, 8, 15/4).
$
Forward solve $L z = P b$:
$
  z_1 &= 3, \
  z_2 &= 8 - (1/3)(3) = 7, \
  z_3 &= 15/4 - (1/2)(3) - (-1/4)(7) = 4.
$
Back solve $U x = z$:
$
  -2 x_3 &= 4 &&=> x_3 = -2, \
  5 x_2 - x_3 &= 7 &&=> x_2 = 1, \
  x_1 + 7 x_2 + 3 x_3 &= 3 &&=> x_1 = 2.
$
Therefore
$
  x = vec(2, 1, -2).
$

== 2. (8 marks) Solving $A^T x = v$ from $P A = L U$

#strong[(a)] From $P A = L U$,
$
  A = P^T L U,
  quad
  A^T = U^T L^T P.
$
Hence $A^T x = v$ can be solved without forming $A^T$:

+ Solve $U^T y = v$ for $y$. Since $U$ is upper triangular, $U^T$ is lower triangular; this is a forward substitution.
+ Solve $L^T z = y$ for $z$. Since $L$ is unit lower triangular, $L^T$ is unit upper triangular; this is a back substitution.
+ Set $x = P^T z$. Applying $P^T$ is just the inverse of the row permutation $P$, so it uses no floating-point operations.

#strong[(b)] Each triangular solve costs $n^2 + O(n)$, and there are two of them. The permutation costs $0$ floating-point operations. Thus
$
  "FLOPs" = 2n^2 + O(n).
$
So $k=2$ and $p=2$.

== 3. (10 marks) Computing $W = b c^T A^(-1)$

#strong[(a)] Form $V = b c^T$ in $O(n^2)$ flops. Factor $A^T = L U$ in $(2/3)n^3 + O(n^2)$ flops. For each $i=1,...,n$, solve
$
  L z = V_i^T, quad U W_i^T = z.
$
Each pair of triangular solves costs $2n^2 + O(n)$ flops. Over all $n$ rows this is $2n^3 + O(n^2)$ flops. Therefore the total is
$
  (2/3)n^3 + 2n^3 + O(n^2) = (8/3)n^3 + O(n^2).
$

#strong[(b)] A more efficient order is to compute the row vector
$
  r^T = c^T A^(-1)
$
first. This is obtained by solving
$
  A^T r = c.
$
Using the factorization $A^T = L U$, this is one pair of triangular solves, costing $2n^2 + O(n)$ flops. Then
$
  W = b c^T A^(-1) = b (c^T A^(-1)) = b r^T,
$
which is an outer product computable in $n^2$ flops. Including the factorization of $A^T$, the total is
$
  (2/3)n^3 + O(n^2).
$

== 4. (8 marks) One step of PageRank

The links in the six-page graph are
$
  1 -> 2, quad 1 -> 3, quad
  2 -> 1, quad 2 -> 3, quad 2 -> 4, quad 2 -> 5,
$
$
  3 -> 2, quad 3 -> 5, quad
  4 -> 2, quad 4 -> 5, quad
  5 -> 1, quad
  6 -> 1, quad 6 -> 4, quad 6 -> 5.
$
The out-degrees are $(2,4,2,2,1,3)$. Let $H$ be the column-stochastic link matrix, so $H_(i j)=1 slash "outdeg"(j)$ if $j -> i$, and $0$ otherwise. With $alpha=3/4$ and $n=6$,
$
  G = alpha H + (1-alpha)/n bold(1) bold(1)^T
    = 3/4 H + 1/24 bold(1) bold(1)^T.
$
Writing all entries over the common denominator $48$,
$
  G = 1/48
  mat(
    2, 11, 2, 2, 38, 14;
    20, 2, 20, 20, 2, 2;
    20, 11, 2, 2, 2, 2;
    2, 11, 2, 2, 2, 14;
    2, 11, 20, 20, 2, 14;
    2, 2, 2, 2, 2, 2
  ).
$
The initial probability vector is
$
  v_0 = 1/3 vec(1, 1, 0, 1, 0, 0).
$
After one step,
$
  v_1 = G v_0
  = 1/3(G_(:,1)+G_(:,2)+G_(:,4))
  = 1/48 vec(5, 14, 11, 5, 11, 2).
$
In decimals,
$
  v_1 approx (0.1042, 0.2917, 0.2292, 0.1042, 0.2292, 0.0417).
$

== 5. (12 marks) Implementing Google PageRank

The notebook `A4Q5.ipynb` implements the basic PageRank iteration. For an adjacency matrix $G$ with $G_(i j)=1$ when page $j$ links to page $i$, let $d_j$ be the out-degree of page $j$, and define
$
  H_(i j) = cases(1/d_j & d_j > 0, 1/n & d_j = 0.)
$
The second case handles dangling pages by distributing their probability uniformly. The Google matrix is
$
  M = alpha H + (1-alpha)/n bold(1) bold(1)^T,
$
and the iteration is
$
  p^((t+1)) = M p^((t)),
$
starting from the uniform vector and stopping when $norm(p^((t+1))-p^((t)))_1 < 10^(-7)$.

For the 14-page graph in the assignment, with $alpha=0.9$, the method converged in $21$ iterations. The PageRank vector, in page order $1,...,14$, is
$
  p approx (0.039234, 0.040325, 0.074545, 0.061323, 0.032275, 0.037291, 0.064123, \
  quad quad 0.093947, 0.117417, 0.054009, 0.021088, 0.216925, 0.115224, 0.032275).
$
The pages in descending order of importance are
$
  12, 9, 13, 8, 3, 7, 4, 10, 2, 1, 6, 5, 14, 11.
$
Page 12 is a dangling page (it has no outgoing links), so its column in $H$ is replaced by the uniform distribution; it receives many incoming links and therefore has the largest score.

#figure(
  image("q5_bar.png", width: 70%),
  caption: [PageRank scores for the 14-page graph with $alpha=0.9$.],
)

== 6. (22 marks) Efficiently solving for cubic splines

#strong[(a)] Let the tridiagonal matrix be stored by
$
  A_l = (a_(2,1), a_(3,2), ..., a_(n,n-1)), quad
  A_d = (a_(1,1), ..., a_(n,n)), quad
  A_u = (a_(1,2), ..., a_(n-1,n)).
$
For $A=L U$, with $L$ unit lower bidiagonal and $U$ upper bidiagonal, the factorization is
$
  L_l[i] = A_l[i]/U_d[i], quad
  U_d[i+1] = A_d[i+1] - L_l[i] U_u[i],
$
for $i=1,...,n-1$, with $U_d=A_d$ and $U_u=A_u$ initially. This is exactly Gaussian elimination without pivoting, specialized to the three diagonals. No dense matrix is formed.

#strong[(b)] With $L_l$, $U_d$, $U_u$, solve $L z=b$ by
$
  z_1=b_1, quad z_i=b_i-L_l[i-1] z_(i-1),
$
and then $U x=z$ by
$
  x_n=z_n/U_d[n], quad
  x_i=(z_i-U_u[i] x_(i+1))/U_d[i].
$
Both loops use only the three stored diagonals.

#strong[(c)] For the natural cubic spline, let
$
  h_i=t_(i+1)-t_i, quad Delta_i=x_(i+1)-x_i.
$
The slope vector $s=(s_1,...,s_n)$ satisfies the tridiagonal system
$
  2s_1+s_2 &= 3 Delta_1/h_1, \
  h_i s_(i-1)+2(h_(i-1)+h_i)s_i+h_(i-1)s_(i+1)
  &= 3(h_i Delta_(i-1)/h_(i-1)+h_(i-1)Delta_i/h_i), quad i=2,...,n-1, \
  s_(n-1)+2s_n &= 3 Delta_(n-1)/h_(n-1).
$
After solving for $s$, the coefficients on $[t_i,t_(i+1)]$ are
$
  a_i &= x_i, quad b_i=s_i, \
  c_i &= (3 Delta_i/h_i-2s_i-s_(i+1))/h_i, \
  d_i &= (s_i+s_(i+1)-2 Delta_i/h_i)/h_i^2.
$
The function `NaturalSpline` builds the three diagonals and right-hand side above, calls `TriMatFactor` and `TriFBSolve`, and returns $a,b,c,d$.

#strong[(d)] `EvaluateSpline` finds the interval with `searchsorted`, sets $tau=t_"val"-t_i$, and returns
$
  a_i+b_i tau+c_i tau^2+d_i tau^3.
$

#strong[(e)] For
$
  t=(0,2,3,6,9,10,12), quad x=(-1,2,3,-1,3,7,2),
$
the computed coefficient vectors are
$
  a &= (-1, thin 2, thin 3, thin -1, thin 3, thin 7), \
  b &= (1.543393, thin 1.413214, thin 0.238662, thin -1.148936, thin 4.357083, thin 2.097424), \
  c &= (0, thin -0.065090, thin -1.109462, thin 0.646930, thin 1.188410, thin -3.448068), \
  d &= (-0.010848, thin -0.348124, thin 0.195155, thin 0.060164, thin -1.545493, thin 0.574678).
$
The interpolant passes through all seven data points and is plotted below.

#figure(
  image("q6_spline.png", width: 85%),
  caption: [Natural cubic spline through the seven data points.],
)

#strong[(f)] `TriMatFactor` performs $n-1$ iterations with one division, one multiplication, and one subtraction each, for $3(n-1)$ flops. `TriFBSolve` performs $n-1$ forward steps (two flops each), one final division, and $n-1$ backward steps (two flops plus one division each), for $5n+O(1)$ flops. Thus the combined factorization and solve cost
$
  3(n-1)+5n+O(1) = 8n+O(1) = O(n)
$
flops. The storage is three vectors of length at most $n$, so it is $O(n)$ as well.
