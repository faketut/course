// CS370 Practice Questions — Questions Only
// Source: ~/workspace/user/files/Practice_Questions__1.pdf
//   "Practice Questions", Saturday, December 5, 2026, 3:41 AM (1 tall scanned page).
// Transcribed 2026-12-10. QUESTIONS ONLY — no solutions.
// Sections are kept in the source order: 7, 6, 5, 4, 2, 1.
// Source labels (e.g. W19 A4, F08 A3, S23 A3, VDS, TB) are kept as small notes.
// The three PageRank directed graphs are preserved as explicit edge lists
// (not drawn). Starred (*) questions are starred in the source.
// Two as-written quirks are flagged in comments below, not silently fixed:
//   - §2 Q2: the -1/4 cubic term with S''(1) = 0 gives c = -1/4, while part (c)
//     states c = 1/4 (see the note at Q2).
//   - §5 Q8(a): norm is defined in the source as a sum (the squared 2-norm),
//     while the claimed factor is 1/sqrt(N) (see the note at Q8).
#set document(title: "CS370 Practice Questions — Questions Only")
#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10pt)
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: false)
#set raw(theme: none)
#let src(label) = text(size: 8.5pt, fill: luma(90))[(#label)]

#align(center)[
  #text(size: 18pt, weight: "bold")[CS370 Practice Questions]
  #v(2pt)
  #text(size: 12pt)[Questions Only]
]
#align(center, text(size: 9pt, fill: luma(90))[Source: "Practice Questions", Saturday, December 5, 2026. Sections in source order: 7, 6, 5, 4, 2, 1.])

= 7. PageRank

== Q1 #src[modified W19 A4] #text(size: 10pt)[\*]

Consider the small web given by the following directed graph on nodes $1, dots, 8$.
Directed edges (from $u$ to $v$), grouped by source node:
$1 -> 2$, $1 -> 7$, $1 -> 8$; $2 -> 3$, $2 -> 4$, $2 -> 7$; $3 -> 7$;
$4 -> 2$, $4 -> 3$, $4 -> 5$; $5 -> 6$; $6 -> 3$, $6 -> 4$, $6 -> 7$, $6 -> 8$;
$7 -> 6$; $8 -> 5$, $8 -> 7$.

#strong[(a)] Construct the Google matrix $M$ for this web.

#strong[(b)] Run the Page Rank algorithm for 3 iterations to find a ranking vector $vec(x)$.
Use $alpha = 0.85$ and the initial ranking vector
$ vec(x)^((0)) = vec(0.1, 0.2, 0.1, 0.2, 0.1, 0.1, 0.1, 0.1) $

#strong[(c)] Determine whether the Page Rank algorithm converged to a tolerance of
$op("TOL") = 10^(-2)$ after 3 iterations.

== Q2 #src[W19 A4]

Show the Google matrix
$ M = alpha (P + 1/R e d^T) + (1 - alpha) 1/R e e^T $
is a positive Markov matrix. \* $0 < alpha < 1$

== Q3 #text(size: 10pt)[\*]

Consider the following graph on nodes $1, dots, 5$.
Directed edges (from $u$ to $v$), grouped by source node:
$1 -> 2$, $1 -> 3$; $2 -> 3$; $3 -> 2$; $4 -> 1$, $4 -> 3$, $4 -> 5$; $5 -> 2$, $5 -> 3$.

#strong[(a)] Construct the Google matrix $M$ for this graph.

#strong[(b)] Perform 3 iterations of the Page Rank algorithm using $alpha = 0.85$ and the
initial ranking vector
$ vec(x)^((0)) = vec(0.2, 0.2, 0.2, 0.2, 0.2) $

#strong[(c)] Determine whether the Page Rank algorithm has converged to a tolerance
$op("TOL") = 10^(-2)$ after 3 iterations. Justify your answer.

#strong[(d)] Based on the resulting ranking vector, rank the pages in decreasing order that
the surfer lands on them.

#strong[(e)] Suppose the edge from 3 to 2 is removed. Explain how the Page Rank algorithm
handles the resulting dead end.

== Q4 #text(size: 10pt)[\*]

Consider a student's study habits represented by the following directed graph.
Nodes: 1. LEARN CS341; 2. STAT ASSIGNMENT; 3. ENGL ESSAY; 4. STUDY CS350;
5. STUDY CS370; 6. DOOMSCROLL.
Directed edges (from $u$ to $v$), grouped by source node:
$1 -> 3$, $1 -> 5$, $1 -> 6$; $2 -> 1$, $2 -> 5$, $2 -> 6$; $3 -> 1$, $3 -> 5$, $3 -> 6$;
$4 -> 5$, $4 -> 6$; $5 -> 1$, $5 -> 2$, $5 -> 6$; $6 -> 1$, $6 -> 2$, $6 -> 3$, $6 -> 5$.
(In particular the pairs $2 <-> 5$ and $2 <-> 6$ are two-way.)

#strong[(a)] Construct the Google matrix $M$ for this directed graph, assuming the student
teleports to each node with equal probability.

#strong[(b)] Perform 3 iterations of the Page Rank algorithm using $alpha = 0.85$ and the
initial vector
$ vec(x)^((0)) = 1/6 [1 1 1 1 1 1]^T $

#strong[(c)] Determine whether the Page Rank algorithm has converged to a tolerance of
$op("TOL") = 10^(-2)$ after 3 iterations. Justify your answer.

#strong[(d)] Based on the resulting ranking vector, estimate the probability that the student
is studying CS370.

#strong[(e)] When randomly switching between activities, the student is more likely to choose
certain activities over others. Suppose the probabilities of teleporting to each activity are
given below. Construct the modified Google matrix $M'$ using these.

STAT ASSIGNMENT: $0.15$; STUDY CS350: $0.05$; LEARN CS341: $0.10$;
ENGL ESSAY: $0.05$; STUDY CS370: $0.45$; DOOMSCROLLING: $0.20$.

#strong[(f)] Perform one iteration of the Page Rank algorithm using $M'$ and the initial
ranking vector from part (b). How has the probability of studying CS370 changed compared to
the first iteration in part (b)?

= 6. Numerical Linear Algebra

== Q1 #src[modified F08 A4]

Consider the following linear system of equations:
$ 1.0 x_1 + 2.0 x_2 + 1.0 x_3 + 1.0 x_4 = 4.0 $
$ 3.0 x_1 + 2.0 x_2 - 1.0 x_3 + 1.0 x_4 = 1.0 $
$ -1.0 x_1 + 4.0 x_2 + 2.0 x_3 + 1.0 x_4 = 4.0 $
$ 4.0 x_1 + 1.0 x_2 - 2.0 x_3 + 1.0 x_4 = -3.0 $

Use the floating point number system $F(10, 4, -10, 10)$ in this question.

#strong[(a)] What is the coefficient matrix $A$ and the right-hand side vector $b$ so that
the linear system is $A x = b$?

#strong[(b)] By hand calculation, carry out Gaussian elimination with row pivoting on the
coefficient matrix $A$ to compute the LU factorization of $A$. i.e. find $P, L, U$ s.t.
$P A = L U$.

#strong[(c)] Solve the linear system using the LU factorization determined in part (b).

#strong[(d)] Solve the new linear system $A x = c$ where $A$ is the same and
$ c = vec(5, 3, 7, 2) $

== Q2 #src[F08 A4]

Let $A$ be an $n times n$ nonsingular matrix, and let $F$ and $G$ be $n times p$ matrices,
where $1 <= p << n$.

You are asked to compute the matrix $W = F G^T A^(-1)$. One possible algorithm is the
following:

- Compute $V = F G^T$.
- Noting that $W = V A^(-1)$, we can write $W A = V$, and by transposing both sides, we
  have $A^T W^T = V^T$.
- Finally, compute $W$ by the Matlab command: `W = (A' \ V')'`.

The Matlab command `A\b` (where $b$ is a single vector) requires
$2/3 n^3 + O(n^2)$ FLOPs.

#strong[(a)] Show that this algorithm requires $8/3 n^3 + 2 p n^2 + O(n^2)$ FLOPs.

#strong[(b)] Suggest a better method that requires only $2/3 n^3 + 4 p n^2 + O(n^2)$ FLOPs.

== Q3 #src[F06 Exam 2]

#strong[(a)] True or False. If $A$ is an $n$-by-$n$ nonsingular matrix, then
$kappa(A) = kappa(A^(-1))$. Briefly explain.

#strong[(b)] True or False. In solving a nonsingular system of linear equations, Gaussian
elimination with partial pivoting usually yields a small residual even if the matrix is
ill-conditioned. Briefly explain.

== Q4 #text(size: 10pt)[\*]

Find a 3-by-3 permutation matrix $P$ and a lower triangular matrix $L$ with unit diagonal
and an upper triangular matrix $U$ such that $P A = L U$ for:

#strong[(a)]
$ mat(-2, 8, -28; 1, 8, 6; 4, 8, 24) $
#strong[(b)]
$ mat(2, 0, 4; 1, -3, 5; 1, 3, -1) $
#strong[(c)]
$ mat(3, 1, 2; 4, 8, 4; 3, 6, 1) $
#strong[(d)]
$ mat(1, 3, 1; 2, 7, 5; -1, -2, 2) $

== Q5 #src[S23 A2]

Consider the system of equations:
$ 12 x_1 + 12 x_2 - 24 x_3 - 48 x_4 = -60 $
$ 4 x_1 + 2 x_3 + 8 x_4 = -4 $
$ 6 x_1 + 4 x_2 - 11 x_3 - 16 x_4 = -30 $
$ -4 x_1 - 12 x_2 + 20 x_3 + 40 x_4 = 36 $

#strong[(a)] Write the coefficient (system) matrix $A$ and the right-hand-side vector $b$
so that $A x = b$.

#strong[(b)] By manual calculation (showing your work), compute the LU factorization (with
row pivoting) of the system matrix in part (a). That is, find $P, L, U$ such that $P A = L U$.

#strong[(c)] Solve the system manually using the LU factorization from part (b). Show your
work.

== Q6 #src[S23 A2]

Suppose $A$ and $B$ are both $N times N$ nonsingular matrices. Give an algorithm to solve
the $N times N$ linear system $A B x = y$ for $x$ in $O(N^2)$ flops, given the LU
factorizations $L_A U_A = P_A A$ and $L_B U_B = P_B B$. Express your algorithm in pseudocode.

== Q7 #src[W19 A4]

Find the $P A = L U$ factorization by hand using row pivoting with maximal pivot for the
following matrix:
$ A = mat(2.0, 1.0, 4.0; -4.0, 0.0, 3.0; 1.0, 1.0, 2.0) $

Use this factorization to solve $A x = b$ where
$ b = vec(3.0, 7.0, 2.0) $

= 5. Discrete Fourier Transforms

== Q1 #src[F08 A3]

#strong[(a)] Let $f = [1 2 3 4]$. Compute the Fourier coefficients of $f$ by hand using the
definition of the DFT.

#strong[(b)] Let $f_n$, $n = 0, dots, N - 1$ be real periodic input data with $N = 2^m$, and
$f_(N+n) = f_n$. Let $F_k$, $k = 0, dots, N - 1$ be the DFT of $f_n$. Show that if the $f_n$
values satisfy the symmetry $f_n = f_(N-n)$ then the Fourier coefficients $F_k$ are all
purely real numbers.

#strong[(c)] Let $f_n$, $n = 0, dots, N - 1$ be given data values (real or complex) and let
$F_k$, $k = 0, dots, N - 1$ be the DFT of $f_n$. Show that
$ sum_(k=0)^(N-1) F_k overline(F_k) = 1/N sum_(n=0)^(N-1) f_n overline(f_n) $

== Q2 #src[F08 A3]

Let $f = [1 2 3 4 1 2 3 4]$. Compute the Fourier coefficients by hand using an FFT algorithm.

#strong[(a)] What are the two vectors $g$ and $h$, each of length 4, that are used in
computing the DFT of $f$?

#strong[(b)] Compute $G$ and $H$, the two DFTs for ${g_i}$ and ${h_i}$, respectively, using
the definition of the DFT of 4 values. Simplify if possible.

#strong[(c)] Let $F$ denote the DFT of the array $f$. Using $G$ and $H$ from part (b),
calculate $F$ as it would be done by the FFT algorithm.

== Q3 #src[S23 A5]

Let $f = [1, 3, 2, 4, 5, 4, 2, 3]^T$. Use the FFT algorithm to compute the DFT of $f$.
Show your work in a butterfly diagram.

== Q4 #src[S23 A5]

Let $f$ be a real-valued signal, $f_n in RR$ for $n = 0, dots, N - 1$. Its Fourier
coefficients are defined using the DFT,
$ F_k = 1/N sum_(n=0)^(N-1) f_n exp((-2 pi i n k)/N) quad "for" k = 0, dots, N - 1 $

Define $g$ to be a reflected version of $f$, so that $g_n = f_(N-n)$. If the Fourier
coefficients of $g$ are $G_k$, prove that
$ G_k = overline(F_k) $

== Q5 #src[W19 A3]

#strong[(a)] Calculate by hand the discrete Fourier transform of $f = (4, -1, 0, 1)$.

#strong[(b)] Calculate by hand the inverse discrete Fourier transform of $F = (1, 2, 3, 2)$.

== Q6 #src[W19 A3]

Let ${F_0, dots, F_(N-1)}$ be the DFT of a sequence ${f_0, dots, f_(N-1)}$ defined by
$F_k = 1/N sum_(n=0)^(N-1) f_n W^(-n k)$ with $W = e^((2 pi i)/N)$ the $N$th root of unity,
$N$ even. Show your work and simplify where possible.

#strong[(a)] Give a formula for $F_k$ for all $k$ when $f_n = W^(-4 n)$ for $n = 0, dots, N - 1$.

#strong[(b)] Give a formula for $F_k$ when $f_n = W^(n+1)$ for $n = 0, dots, N - 1$.

#strong[(c)] Give a formula for $F_(2 k)$ for all $k$ when $f_n = (-1)^n$ for $n = 0, dots, N - 1$.

== Q7 #src[W19 A3]

Consider the sequence of 8 numbers $f = (1, 4, 6, 4, -1, -4, -6, -4)$.

#strong[(a)] What are the two arrays ($g$ and $h$, each of length 4) that are used in
computing the DFT of $f$ by the FFT method?

#strong[(b)] Compute $G$ and $H$, the two DFTs for ${g_i}$ and ${h_i}$, respectively, using
the definition of DFT of 4 values.

#strong[(c)] Using $G$ and $H$ from part (b), write out the DFT of the array $f$.

#strong[(d)] Using the FFT butterfly algorithm, compute by hand the DFT of $f$.

== Q8 #src[W19 A3]

#strong[(a)] Let $f_n$, $n = 0, dots, N - 1$, be given data values (which may be real or
complex) and let $F_k$, $k = 0, dots, N - 1$ be the Fourier coefficients of the data. Show
that
$ op("norm")(F) = 1/sqrt(N) op("norm")(f) $
where
$ op("norm")(a) = sum_(k=0)^(N-1) a_k overline(a_k) $
// Note: as written, op("norm") here is the squared 2-norm, for which the factor would
// be 1/N rather than 1/sqrt(N); transcribed exactly as in the source.

#strong[(b)] Let $F_k$ be the DFT of the sequence $1, 2, dots, N$. Show that
$ sum_(k=0)^(N-1) |F_k|^2 = (2 N^2 + 3 N + 1)/6 $

= 4. Differential Equations

== Q1 #src[W16 A5 / F08 A5]

Compute two Euler steps of size $h = 0.1$ for the initial value problem:
$ (d x(t))/(d t) = 4 x(t) - 2 y(t) - 4 t - 2 $
$ (d y(t))/(d t) = 3 x(t) + 5 t $
$ x(0) = 4, quad y(0) = -5 $

== Q2 #src[S23 A3]

Prove that
$ x(t) = 3 e^t - 2 e^(2 t) $
$ y(t) = 3 e^t - 4 e^(2 t) $
is a solution to the IVP
$ x'(t) = y(t) $
$ y'(t) = -2 x(t) + 3 y(t) $
$ x(0) = 1, quad y(0) = -1 $

== Q3 #src[S23 A3]

Compute two Euler steps of size $h = 0.1$ for the initial value problem
$ (d x)/(d t) = x y - t + 2 $
$ (d y)/(d t) = (3 x)/y + 5 t x $
$ x(1) = 2, quad y(1) = -3 $

== Q4

Prove that the local truncation error for Backward Euler's method is $O(h^2)$.

== Q5 #src[VDS]

Consider the differential equation $(d y)/(d x) = y$ for which $y = 1$ when $x = 0$.

Use Euler's method with step length of $0.25$ to find an estimate for the value of $y$
when $x = 1$.

== Q6 #src[VDS]

$(d y)/(d x) = (y + 2)/(x y + 1)$, $h = 0.5$, $y(0) = 1$. Estimate $y(2)$.

== Q7 #src[VDS]

$(d y)/(d x) - 2 y = sin x$, $y(0) = 1$, $h = 0.1$. Estimate $y(0.5)$.

== Q8 #src[VDS]

$h = 0.1$, $y(0) = 2$, $(d y)/(d x) = (1 - 2 x) y$. Estimate $y(0.5)$.

== Q9 #src[TB]

Consider the IVP $(d y)/(d x) = x - y$, $y(0) = 0$.

#strong[(a)] Use Euler's method with 5 steps to approximate value of $y$ when $x = 1$.

#strong[(b)] Use Euler's method with 10 steps to approximate $y(1)$.

#strong[(c)] Compare the approximate values for $y(1)$ found in (a) and (b) to the actual
value using the solution $y = e^(-x) + x - 1$. Comment.

== Q10 #src[W19 A2]

Suppose we are solving the ordinary differential equation $y'(t) = f(t, y(t))$.

Determine the local truncation error of the method
$ y_(n+1) = 4 y_n - 3 y_(n-1) - 2 h f(t_(n-1), y_(n-1)) $
where $y_n$ is an approximation to $y(t_n)$, and $t_n = n h$ with the stepsize.

== Q11 #src[W19 A2]

Consider the second-order Runge-Kutta method given by:
$ t_(n+1)^* = t_n + (2 h)/3 $
$ y_(n+1)^* = y_n + 2/3 h f(t_n, y_n) $
$ y_(n+1) = y_n + h/4 [f(t_n, y_n) + 3 f(t_(n+1)^*, y_(n+1)^*)] $

Analyse the stability of this method by applying the test equation
$ y'(t) = -lambda y(t), quad lambda > 0 $

What is your conclusion about stability limitations on $h$?

= 2. Interpolation

== Q1 #src[F08 A2]

For $n = 1, 2,$ and $3$, derive the Lagrange form of the polynomial $p_n (x)$ of degree $n$
which interpolates the following data: $(x_i, f(x_i))$, $1 <= i <= 4$

where $f(x) = sin(e^x - 2)$

and where $x_1 = 0.6$, $x_2 = 0.7$, $x_3 = 0.8$, $x_4 = 1.0$.

For each $n$, calculate the resulting estimate for the value of the function at $x = 0.9$
and calculate its absolute error.

== Q2 #src[F08 A2]

Consider the following alternative representation for a cubic spline $S(x)$:
$ S(x) = cases(
  a + b (x - 1) + c (x - 1)^2 - 1/4 (x - 1)^2 (x - 2) quad & 1 <= x <= 2,
  e + f (x - 2) + g (x - 2)^2 + 1/4 (x - 2)^2 (x - 3) quad & 2 <= x <= 3
) $

With boundary conditions:
$ (d^2 S)/(d x^2) (1) = 0, quad (d^2 S)/(d x^2) (3) = 0 $
// Note: as written, the -1/4 term in the first piece gives S''(1) = 2c + 1/2,
// so S''(1) = 0 would give c = -1/4, while part (c) below states c = 1/4.
// Transcribed exactly as in the source; the inconsistency is the source's.

#strong[(a)] What are the conditions on the coefficients $a$ through $g$ such that $S(x)$
interpolates the points $(1, 1)$, $(2, 1)$, and $(3, 0)$? Deduce the values of $a$ and $e$.

#strong[(b)] What is the condition on the coefficients such that $S'(x)$ is continuous at
$x = 2$?

#strong[(c)] Show that enforcing the boundary conditions at $x = 1$ and $x = 3$ leads to
$c = 1/4$ and $g = -1/2$.

#strong[(d)] Compute the values of $b$ and $f$ from part (a).

#strong[(e)] To ensure $S(x)$ is a cubic spline, what other condition needs to be checked?

== Q3 #src[F23 A1]

Given 2 constant parameters, $u$ and $v$, determine whether there exists a cubic polynomial
$p(x)$ such that
$ p(0) = 3, quad p'(0) = 4 u, quad p(1) = 3 + 5 u, quad p''(1) = -4 v + 6 u $

If such a polynomial exists, determine the coefficients of $p(x)$ in terms of $u$ and $v$.

== Q4 #src[F23 A1]

Write down the linear system of 5 equations needed to determine the derivative values
$s_1, s_2, s_3, s_4, s_5$ for the cubic spline $S(x)$ going through the points
$(-3, 0)$, $(0, 5)$, $(1, 3)$, $(3, 2)$, $(4, 1)$ and having a prescribed slope of $-1$ at the
left end ($x = -3$), and a free boundary condition at the right end ($x = 4$).

The system should be given in the form $T vec(s) = vec(r)$.

== Q5 #src[F06 Exam 2]

Find numerical values $S'(0)$ and $S'(3)$ for the cubic spline below
$ S(x) = cases(
  S_1 (x) = 1 + alpha x + 2/3 x^2 - 1/3 x^3 quad & x in [0, 2],
  S_2 (x) = -7 + 13 x - 16/3 x^2 + beta x^3 quad & x in [2, 3]
) $

== Q6 #src[W25 A1]

Given 2 constant parameters, $u$ and $v$, determine whether there exists a unique cubic
polynomial $p(x)$ such that
$ p(0) = 1, quad p'(0) = v, quad p'(1) = v + 6 u, quad p''(1) = 8 u $

If such a polynomial exists, determine the coefficients of $p(x)$ in terms of $u$ and $v$.

== Q7 #src[W25 A1]

Write down the linear system of 5 equations needed to determine the derivative values
$s_1, s_2, s_3, s_4, s_5$ for the cubic spline $S(x)$ going through the points
$(-2, 2)$, $(0, -1)$, $(1, -1)$, $(3, 3)$, $(6, 2)$ and having clamped boundary conditions
at both ends with $S'(-2) = S'(6) = 1$.

The system should be given in the form $T vec(s) = vec(r)$.

== Q8 #src[S23 A4]

Consider the following alternative representation for a cubic spline, $S(x)$:
$ S(x) = cases(
  20 + 25 x + 18 x^2 + a_1 x^3 quad & -3 <= x < -1,
  26 + a_2 x + a_3 x^2 + a_4 x^3 quad & -1 <= x < 0,
  26 + 19 x + a_5 x^2 + x^3 quad & 0 <= x <= 3
) $

Is it possible to find values for ${a_1, a_2, a_3, a_4, a_5}$ so that $S(x)$ is a natural
cubic spline? Justify your answer.

== Q9 #src[F24 A2]

You are given three data points $(-1, 4)$, $(0, 5)$, $(2, 4)$.

#strong[(a)] Write out and solve the linear system of equations needed to determine the
interpolating polynomial of degree 2 for these points. The polynomial should be of the form
$p(x) = c_1 + c_2 x + c_3 x^2$.

#strong[(b)] Express the same interpolation using Lagrange polynomials. Your answer must
spell out each of the $L_i (x)$ basis functions, and the corresponding coefficient for each
$L_i (x)$.

== Q10 #src[F24 A2]

Consider the piecewise polynomial function to interpolate the points $(0, 1)$, $(1, 2)$,
$(2, -3)$.
$ S(x) = cases(
  a - x + b x^2 - 6 x^3 quad & 0 <= x < 1,
  2 - 3 (x - 1) - 10 (x - 1)^2 + c (x - 1)^3 quad & 1 <= x <= 2
) $

#strong[(a)] Write all of the conditions that must be satisfied in order for $S(x)$ to be
a cubic spline with clamped boundary conditions $S'(0) = -1$ and $S'(2) = 1$ that interpolates
the given points. Determine the values of the unknown coefficients $(a, b, c)$.

#strong[(b)] Suppose we choose to interpolate the same points using a single interpolating
polynomial $P(x)$, rather than a spline. Express this interpolation using Lagrange
polynomials.

= 1. Floating Point Number Systems

== Q1 #src[F08 A1]

Consider the floating point number system $F(2, 5, -10, 10)$.

#strong[(a)] What is the smallest positive normalized floating point number?

#strong[(b)] What is the largest positive normalized floating point number?

#strong[(c)] What is the largest value $a in F(2, 5, -10, 10)$ such that $e^a$ can be
represented (by rounding) without resulting in overflow?

== Q2 #src[F08 A1]

Consider a fictitious floating point number system composed of the following numbers:
$ S = {plus.minus d_1 dot d_2 d_3 times 2^(plus.minus y) : d_2, d_3, y = 0 "or" 1, d_1 = 1 "unless" d_1 = d_2 = d_3 = 0} $

#strong[(a)] Plot $S$ on the real axis.

#strong[(b)] Indicate on the plot the regions of OFL (overflow) and UFL (underflow).

#strong[(c)] How many elements are contained in $S$?

#strong[(d)] What is the value of $E$ (machine epsilon)?

== Q3 #src[F08 A1]

Carry out a roundoff error analysis to show that, in a floating point number system, if
$a b + c != 0$ then
$ (|a b + c - ((a ⊗ b) ⊕ c)|)/(|a b + c|) <= (|a b|)/(|a b + c|) dot E (1 + E) + E $
where $E$ denotes machine epsilon. Justify each inequality that you introduce.

== Q4 #src[F23 A1]

Consider the normalized floating-point number system $F(beta = 4, t = 5, L = -10, U = 10)$,
with elements of the form $0. d_1 d_2 d_3 d_4 d_5 times 4^p$ where $-10 <= p <= 10$ using
rounding.

For the following questions, state your answers in base-4 (base-10 ok for exponents).

#strong[(a)] What are the smallest and largest positive values in $F$?

#strong[(b)] What is the value of $((0.0321223)_4)/((10)_4)$ using this number system?

#strong[(c)] What is machine epsilon for $F$?

#strong[(d)] What fraction of normalized numbers in $F$ are smaller in magnitude than 1?
(You can use base-10)

== Q5 #src[F06 Exam 2]

Consider the floating point number system $F(10, 5, -5, 10)$ with rounding.

#strong[(a)] What is the unit rounding error?

#strong[(b)] Is the number $1/3$ in this FNPS? What is $op("fl")(1/3)$?

#strong[(c)] Show that floating point add $10.000 ⊕ 0.0008$ has a relative error no greater
than the unit rounding error.

== Q6 #src[W25 A1]

Suppose $x$ is a number that can be exactly represented in some floating point system $F$.
Give a bound on the relative error of the floating point calculation
$ (x ⊗ x) ⊖ 1 $
with respect to the true value of $x^2 - 1$ in terms of machine epsilon $E$ (assuming we can
drop/ignore terms proportional to $E^2$ and higher powers of $E$, and no overflow or
underflow occurs). You may assume the number 1 is exactly represented in $F$.

Repeat your analysis for the equivalent expression $(x ⊖ 1) ⊗ (x ⊕ 1)$.

Which of the methods is better?

== Q7 #src[F24 A1]

Consider a normalized floating-point number system $F(2, t, -20, 20)$, where the distance
between 19 and the next larger floating-point number is $2^(-5)$.

#strong[(a)] Determine the distance between 60 and the next larger floating-point number.

#strong[(b)] Determine the smallest positive floating-point number in this system.

== Q8 #src[F24 A1]

Suppose you want to evaluate the function
$ f(x) = (1 - cos^2 x) e^(-x) $
where $x$ is close to zero but not exactly zero.

#strong[(a)] Come up with an alternative, but mathematically equivalent, expression of $f(x)$
that does not involve subtraction.

#strong[(b)] Which computation, your expression in (a) or the original expression of $f(x)$,
can we expect to be more accurate under a floating point number system? Explain your
reasoning.

== Q9 #src[F24 A1]

Suppose $x$ and $y$ are two numbers exactly represented in a given floating point number
system. Give a bound on the relative error of the floating point calculation
$ (y ⊖ 1) ⊗ x $
with respect to the true value of $(y - 1) x$, in terms of machine epsilon $E$, assuming no
overflow/underflow. Simplify as much as possible.
