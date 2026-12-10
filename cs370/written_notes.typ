// CS370 Written Notes — combined transcription (Lectures 2-5, 7-11a, 12-16, 17-20)
// Sources: course/cs370/written_notes/ — 18 scanned handwritten PDFs, 70 pages total.
//   Lectures 2-5: Notes_FP_Lecture_02, Notes_Interp_Written_Lecture_03,
//     Notes_Interp_Lecture_04, Notes_Interp_Lecture_05 (14 pp)
//   Lectures 7-11a: Notes_ODE_Lecture_071, _08, _09, _10, _11a (20 pp)
//   Lectures 12-16: Notes_Fourier_Lecture_12, _13, _14, _15,
//     Notes_Fourier_NLA_Lecture_16 (23 pp)
//   Lectures 17-20: notes_NLA_Lecture_17, Notes_NLA_Lecture_18, _19, _20 (13 pp)
// Transcribed faithfully from the scans; formulas in real Typst math mode.
// Diagrams are described in words in [brackets]. "[illegible: ...]" marks
// anything that could not be read with confidence. Transcriber notes flag
// slips/discrepancies in the original notes themselves.
// Gaps: no written notes were supplied for Lectures 1, 6, or 11 (full).
// Per-lecture source files live in written_notes_transcribed/ (fp_interp.typ,
// ode.typ, fourier.typ, nla.typ).
#set document(title: "CS370 Written Notes — Lectures 2-20 (Transcribed)")
#set page(
  paper: "us-letter",
  margin: (x: 0.9in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10.5pt, font: "New Computer Modern")
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: true)

#align(center)[
  #text(size: 20pt, weight: "bold")[CS370 Written Notes]
  #v(4pt)
  #text(size: 12pt)[Lectures 2–20 — Transcribed from Handwritten Notes]
  #v(2pt)
  #text(size: 10pt)[18 scanned lecture PDFs, 70 pages · Lectures 1, 6, and 11 (full) not supplied]
]

= Lecture 2: Floating Point

== Machine Epsilon Example

What is machine epsilon $E$ for an FP system $F = {beta = 10, t = 3, L = -5, U = 5}$ under round-to-nearest?

$
  E = 1/2 beta^(1 - t) = 1/2 (10)^(1 - 3) = 5 times 10^(-3)
$

Why? Consider the smallest representable number above 1. We have $1 = 0.100 times 10^1$ in $F$. Next larger number is $0.101 times 10^1$. For $op("fl")(1 + E)$ to exceed 1, we must add $0.0005 times 10^1 = 5 times 10^(-3)$ to get halfway to the next number, where rounding up occurs.

Under truncation $E = beta^(1 - t) = 10^(1 - 3) = 10^(-2)$ instead.

== Round-Off Error Analysis

Consider relative error of $(a plus.circle b) plus.circle c$ for $a, b, c in F$.

$
  E_"rel" = (|(a plus.circle b) plus.circle c - (a + b + c)|)/(|a + b + c|) = (|((a + b)(1 + delta_1) plus.circle c) - a - b - c|)/(|a + b + c|)
$

$
  = (|((a + b)(1 + delta_1) + c)(1 + delta_2) - a - b - c|)/(|a + b + c|)
$

$
  = (|(a + b + (a + b) delta_1 + c)(1 + delta_2) - a - b - c|)/(|a + b + c|)
$

$
  = (|a + b + c + (a + b) delta_1 + (a + b + c + (a + b) delta_1) delta_2 - a - b - c|)/(|a + b + c|)
$

(the $a + b + c$ terms cancel)

$
  = (|(a + b) delta_1 + (a + b) delta_1 delta_2 + (a + b + c) delta_2|)/(|a + b + c|)
$

$
  <= (|(a + b) delta_1| + |(a + b) delta_1 delta_2| + |(a + b + c) delta_2|)/(|a + b + c|)
$
by tri. inequality

$
  <= (|a + b| |delta_1| + |a + b| |delta_1| |delta_2|)/(|a + b + c|) + (|a + b + c|)/(|a + b + c|) |delta_2|
$
by abs. value rules for products

$
  <= (|a + b| E + |a + b| E^2)/(|a + b + c|) + E
$
using $|delta_i| <= E$

$
  <= (|a + b|)/(|a + b + c|) (E + E^2) + E
$

This gives us a bound on the relative error for the calculation $(a plus.circle b) plus.circle c$.

Normally, you would stop there. Now, let's weaken the bound slightly.

$
  E_"rel" <= (|a + b|)/(|a + b + c|) (E + E^2) + (|a + b + c|)/(|a + b + c|) E
$

$
  <= (|a| + |b| + |c|)/(|a + b + c|) (E + E^2) + (|a| + |b| + |c|)/(|a + b + c|) E
$

(Here $|c|$ was added to the numerator of the first term, as marked "added!" in the notes, to weaken the bound.)

$
  <= (|a| + |b| + |c|)/(|a + b + c|) (2 E + E^2)
$

This bound will apply to both $(a plus.circle b) plus.circle c$ and $a plus.circle (b plus.circle c)$, (i.e. order doesn't matter, but the bound is not as good.)

You can check this by starting from $a plus.circle (b plus.circle c)$ and doing the same analysis.

= Lecture 3: Interpolation

== Stability Analysis

Consider the recursive rule to solve the integral given as

$
  I_0 = log((1 + alpha)/alpha), quad I_n = 1/n - alpha I_(n - 1).
$

Assume there is some initial error $epsilon_0$ in $I_0$ (e.g. FP round-off error)

$
  epsilon_0 = (I_0)_A - (I_0)_E
$

where $(I_0)_A$ is the numerical approximation and $(I_0)_E$ is the exact value.

We ignore any subsequent error introduced along the way. What is $epsilon_n$, the (signed) error after $n$ steps? Does $epsilon$ grow or shrink?

Exact and approximate solutions both follow the recursion so...

$
  epsilon_n &= (I_n)_A - (I_n)_E \
  &= (1/n - alpha (I_(n - 1))_A) - (1/n - alpha (I_(n - 1))_E) \
  &= -alpha ((I_(n - 1))_A - (I_(n - 1))_E) = -alpha epsilon_(n - 1)
$

We have a simple recursion for $epsilon$, so we can find the closed form solution:

$
  epsilon_n = -alpha epsilon_(n - 1) = -alpha (-alpha epsilon_(n - 2)) = dots.c
$

$
  epsilon_n = (-alpha)^n epsilon_0
$

Hence initial error is scaled by $(-alpha)^n$ after $n$ steps. 2 cases:
1) $|alpha| <= 1$: Error does not grow — stable!
2) $|alpha| > 1$: Error grows continually — unstable!

For this (well-conditioned) problem, our algorithm's stability depends on the parameter $alpha$.

== Linear Interpolation / Fitting

Line equation: $y = a x + b = p(x)$

Points $(x_1, y_1) = (1, 2)$, $(x_2, y_2) = (-1, 4)$

Plug in to solve for $a, b$ coefficients.

1) $2 = a (1) + b arrow.r a = 2 - b$ \
2) $4 = a (-1) + b arrow.r a = b - 4$

$therefore 2 - b = b - 4 arrow.r b = 3$

$a = 2 - (3) = -1$

$therefore$ Line is $p(x) = (-1) x + 3$

== Cubic Polynomial Example

Data points: $(0, 1), (1, 2), (2, 0), (3, 3)$

Find the linear system for the coefficients of the cubic $y = p(x) = C_1 + C_2 x + C_3 x^2 + C_4 x^3$

Plug in data:

1) $1 = C_1$ \
2) $2 = C_1 + C_2 + C_3 + C_4$ \
3) $0 = C_1 + 2 C_2 + 4 C_3 + 8 C_4$ \
4) $3 = C_1 + 3 C_2 + 9 C_3 + 27 C_4$

Linear system:

$
  mat(1, 0, 0, 0; 1, 1, 1, 1; 1, 2, 4, 8; 1, 3, 9, 27) vec(C_1, C_2, C_3, C_4) = vec(1, 2, 0, 3)
$

Solution: $C_1 = 1$, $C_2 = 31/6$, $C_3 = -11/2$, $C_4 = 4/3$

== Lagrange Polynomials for 2 points

Data: $(x_1, y_1) = (1, 2)$, $(x_2, y_2) = (-1, 4)$

Find $L_1 (x)$, $L_2 (x)$, and $p(x)$ in terms of the $L_i (x)$'s.

$
  L_1 (x) = (x - x_2)/(x_1 - x_2) = (x - (-1))/(1 - (-1)) = (x + 1)/2 quad therefore L_1 (x_1) = 1, quad L_1 (x_2) = 0
$

$
  L_2 (x) = (x - x_1)/(x_2 - x_1) = dots.c = (1 - x)/2 quad therefore L_2 (x_1) = 0, quad L_2 (x_2) = 1
$

The polynomial is

$
  p(x) &= y_1 L_1 (x) + y_2 L_2 (x) \
  &= 2 ((x + 1)/2) + 4 ((1 - x)/2) \
  &= x + 1 + 2 - 2 x \
  &= -x + 3
$

Same line, constructed differently.

= Lecture 4: Interpolation

== Hermite Interpolation for 2 points

Fit a cubic $p(x) = a + b x + c x^2 + d x^3$ given "Hermite data", i.e. values and slopes.

$
  p(x_1) = y_1, quad p'(x_1) = s_1 \
  p(x_2) = y_2, quad p'(x_2) = s_2
$

2 values, 2 derivatives. Solve for the coefficients.

e.g. $p(0) = 0$, $p'(0) = 1$; $p(1) = 3$, $p'(1) = 0$

First, the derivative is $p'(x) = b + 2 c x + 3 d x^2$. Now plug in to get equations...

$
  p(0) = a = 0 \
  p'(0) = b = 1 \
  p(1) = a + b + c + d = 3 \
  p'(1) = b + 2 c + 3 d = 0
$

This is again a linear system. One way to solve is...

1) $1 + c + d = 3$, by plugging in $a$ and $b$, \
2) $1 + 2 c + 3 d = 0$, so $c = 2 - d$, plug into 2)

So $1 + 2 (2 - d) + 3 d = 0 arrow.r d = -5$

Plug back in for $c = 2 - d = 2 - (-5) = 7$

$therefore p(x) = 0 + x + 7 x^2 - 5 x^3$

== Closed Form Hermite Interpolation

Let our data be $x_1, y_1, s_1, x_2, y_2, s_2$.

We'll use the polynomial form

$
  p(x) = a + b (x - x_1) + c (x - x_1)^2 + d (x - x_1)^3
$

which simplifies our expressions slightly.

Derivative is $p'(x) = b + 2 c (x - x_1) + 3 d (x - x_1)^2$

Plug in data:

$
  p(x_1) = a = y_1 \
  p'(x_1) = b = s_1 \
  p(x_2) = a + b (x_2 - x_1) + c (x_2 - x_1)^2 + d (x_2 - x_1)^3 = y_2 \
  p'(x_2) = b + 2 c (x_2 - x_1) + 3 d (x_2 - x_1)^2 = s_2
$

Solving this system is a useful exercise (try it!), and gives:

$
  a = y_1, quad b = s_1, quad c = (3 y_1' - 2 s_1 - s_2)/(Delta x_1), quad d = (s_2 + s_1 - 2 y_1')/(Delta x_1^2)
$

where $Delta x_1 = x_2 - x_1$ (interval width) and $y_1' = (y_2 - y_1)/(Delta x_1)$ (slope of a linear fit).

We can now plug data in directly to solve a cubic Hermite problem — no linear solve required!

== Closed Form Hermite Example

Fit a cubic for $x_1 = 0$, $y_1 = 0$, $s_1 = 1$; $x_2 = 1$, $y_2 = 3$, $s_2 = 0$

$
  Delta x_1 = x_2 - x_1 = 1 - 0 = 1 \
  y_1' = (y_2 - y_1)/(Delta x_1) = (3 - 0)/1 = 3
$

Then

$
  a_1 = y_1 = 0 \
  b_1 = s_1 = 1 \
  c_1 = (3 y_1' - 2 s_1 - s_2)/(Delta x_1) = (3 (3) - 2 (1) - 0)/1 = 7 \
  d_1 = (s_2 + s_1 - 2 y_1')/(Delta x_1^2) = (0 + 1 - 2 (3))/(1^2) = -5
$

$
  therefore p(x) &= a_1 + b_1 (x - x_1) + c_1 (x - x_1)^2 + d_1 (x - x_1)^3 \
  &= 0 + 1 (x - 0) + 7 (x - 0)^2 - 5 (x - 0)^3 \
  &= x + 7 x^2 - 5 x^3
$

Same polynomial as before.

= Lecture 5: Interpolation

== Cubic Splines via Hermite

Start from the Hermite closed form on the $i$-th interval:

$
  S_i (x) = a_i + b_i (x - x_i) + c_i (x - x_i)^2 + d_i (x - x_i)^3
$

Note: $S_i (x)$ is the $i$-th polynomial, $s_i$ is the slope at knot $i$.

Its 2nd derivative is:

$
  S_i'' (x) &= 2 c_i + 6 d_i (x - x_i) \
  &= 2 ((3 y_i' - 2 s_i - s_(i + 1))/(Delta x_i)) + 6 ((s_i + s_(i + 1) - 2 y_i')/(Delta x_i^2)) (x - x_i)
$

To force matching 2nd derivatives at the knot between intervals $i$ and $i + 1$, set $S_i'' (x_(i + 1)) = S_(i + 1)'' (x_(i + 1))$, for $i = 1$ to $n - 2$:

$
  S_i'' (x_(i + 1)) = 2 (3 y_i' - 2 s_i - s_(i + 1))/(Delta x_i) + 6 (s_i + s_(i + 1) - 2 y_i')/(Delta x_i^2) (x_(i + 1) - x_i)
$

$
  S_(i + 1)'' (x_(i + 1)) = 2 (3 y_(i + 1)' - 2 s_(i + 1) - s_(i + 2))/(Delta x_(i + 1)) + 6 (s_(i + 1) + s_(i + 2) - 2 y_(i + 1)')/(Delta x_(i + 1)^2) (x_(i + 1) - x_(i + 1))
$

(The second term of $S_(i + 1)'' (x_(i + 1))$ is zero, since $x_(i + 1) - x_(i + 1) = 0$.)

Equate to get conditions on slopes $s_i$ at knots. We find:

$
  (2 s_i + 4 s_(i + 1) - 6 y_i')/(Delta x_i) = (6 y_(i + 1)' - 4 s_(i + 1) - 2 s_(i + 2))/(Delta x_(i + 1))
$

Cross-multiply and take $s_i$ unknowns to the left side:

$
  Delta x_(i + 1) s_i + 2 (Delta x_i + Delta x_(i + 1)) s_(i + 1) + Delta x_i s_(i + 2) = 3 (Delta x_(i + 1) y_i' + Delta x_i y_(i + 1)')
$

Reindex $i arrow.l i + 1$ so that we have one equation per inner knot $i$, for $i = 2$ to $n - 1$:

$
  Delta x_i s_(i - 1) + 2 (Delta x_(i - 1) + Delta x_i) s_i + Delta x_(i - 1) s_(i + 1) = 3 (Delta x_i y_(i - 1)' + Delta x_(i - 1) y_i')
$

All that remains is two boundary conditions for ends...

== Boundary Conditions for (Efficient) Cubic Splines

We need conditions (equations) for $i = 1$ and $i = n$ to complement the $n - 2$ interior node equations.

1) Clamped Case (given slope):

$
  S_1' (x_1) = s_1^*, quad S_(n - 1)' (x_n) = s_n^*
$

where $s_1^*, s_n^*$ are given. Then $s_1 = s_1^*$, $s_n = s_n^*$ are our equations.

2) Natural / free / variational: Zero second derivative at ends,

$
  S_1'' (x_1) = 0 quad "and" quad S_(n - 1)'' (x_n) = 0.
$

Our earlier derivation for 2nd derivative gives

$
  S_1'' (x_1) = 2 c_1 + 6 d_1 (x_1 - x_1) = 0
$

so $c_1 = (3 y_1' - 2 s_1 - s_2)/(Delta x_1) = 0$.

Simplifying we find $s_1 + 1/2 s_2 = 3/2 y_1'$.

Likewise for $S_(n - 1)'' (x_n) = 0$...

$
  S_(n - 1)'' (x_n) = 2 c_(n - 1) + 6 d_(n - 1) (x_n - x_(n - 1)) = 0
$

where $x_n - x_(n - 1) = Delta x_(n - 1)$. Expand $c$ and $d$:

$
  2 (3 y_(n - 1)' - 2 s_(n - 1) - s_n)/(Delta x_(n - 1)) + 6 (s_n + s_(n - 1) - 2 y_(n - 1)')/(Delta x_(n - 1)) = 0
$

Simplifying gives: $1/2 s_(n - 1) + s_n = 3/2 y_(n - 1)'$.

== "Efficient" Spline Example Problem

Find the linear system for a cubic spline with $(x_i, y_i)$ points $(0, 1), (2, 1), (3, 3), (4, -1)$ with clamped boundaries of $S_1' (x_1) = 1$, $S_(n - 1)' (x_n) = -1$.

Solution: Compute all $Delta x_i$ and $y_i'$ for $i = 1$ to 3 (intervals)

$
  Delta x_1 = 2 - 0 = 2, quad y_1' = (1 - 1)/2 = 0 \
  Delta x_2 = 3 - 2 = 1, quad y_2' = (3 - 1)/1 = 2 \
  Delta x_3 = 4 - 3 = 1, quad y_3' = (-1 - 3)/1 = -4
$

Find the rows for $i = 1$ to 4 (one per node):

$i = 1$ is a boundary: $s_1 = 1$ so $T_1 = [1 quad 0 quad 0 quad 0]$, $r_1 = 1$.

$i = 2$ is an interior:

$
  Delta x_2 s_1 + 2 (Delta x_2 + Delta x_1) s_2 + Delta x_1 s_3 &= 3 (Delta x_2 y_1' + Delta x_1 y_2') \
  s_1 + 2 (1 + 2) s_2 + 2 s_3 &= 3 (1 dot 0 + 2 dot 2) \
  s_1 + 6 s_2 + 2 s_3 &= 12
$

so $T_2 = [1, 6, 2, 0]$, $r_2 = 12$.

Likewise for $i = 3$ and 4. The system $T vec(s) = vec(r)$ is

$
  T = mat(1, 0, 0, 0; 1, 6, 2, 0; 0, 1, 4, 1; 0, 0, 0, 1), quad vec(r) = vec(1, 12, -6, -1)
$

Solve for $s_i$'s and plug into Hermite closed form to get coefficients $a_i, b_i, c_i, d_i$ for each $S_i (x)$ polynomial (cubic).

== Spline Problem #2

Give the conditions that should be satisfied for $S(x)$ below to be a valid cubic spline.

$
  S(x) = cases(
    5/3 + (16/3) x + a x^2 + x^3 quad "on" [-1, 1],
    -7/3 + b x + (22/3) x^2 + (2/3) x^3 quad "on" [1, 2]
  )
$

In this case we only need to check the interpolating and derivative conditions hold at $x = 1$, since no boundary conditions (BC) are stated.

Interpolating: $S_1 (1) = S_2 (1) arrow.r 5/3 + 16/3 (1) + a + 1 = -7/3 + b + 22/3 + 2/3$ (1)

First Derivative: $S_1' (1) = S_2' (1) arrow.r$ need derivatives...

$
  S_1' (x) = 16/3 + 2 a x + 3 x^2, quad S_2' (x) = b + 44/3 x + 2 x^2
$

Plug in $x = 1$, we require (2):

$
  16/3 + 2 a + 3 = b + 44/3 + 2
$

Second derivative: $S_1'' (1) = S_2'' (1)$

$
  S_1'' (x) = 2 a + 6 x, quad S_2'' (x) = 44/3 + 4 x
$

(The notes write $S_2'' (1)$ for the second formula above, a slip for $S_2'' (x)$.) So we need $2 a + 6 = 44/3 + 4$ (3)

There is no solution satisfying (1) to (3) for both $a$ and $b$, so this can never be a valid cubic spline.

= Lecture 7: Forward Euler

Source: Notes_ODE_Lecture_071.pdf, 6 pages.

== Forward Euler Example

IVP: $y'(t) = 2 y(t)$ with $t_0 = 1$ and $y(t_0) = y_0 = 3$. Here $2 y(t)$ is the dynamics function, and $t_0 = 1$, $y(t_0) = y_0 = 3$ are the initial conditions.

Solve with F.E. for step size $h = 1$ to $t = 5$.

F.E. is $y_(n+1) = y_n + h f(t_n, y_n)$, so $y_(n+1) = y_n + (1)(2 y_n) = 3 y_n$.

#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: (center, center, center, center),
  stroke: 0.4pt,
  table.header([$n$], [$t_n$], [$y_n$], [$y(t_n)$]),
  [0], [1], [3], [3],
  [1], [2], [9], [22.2],
  [2], [3], [27], [163.8],
  [3], [4], [81], [1210],
  [4], [5], [243], [8943],
)

Here $y_n$ is the numerical solution and $y(t_n)$ is the exact solution for comparison (formula from last class).

Now solve the same problem with time step $h = 1/2$ and compare. Then $y_(n+1) = y_n + 1/2 (2 y_n) = 2 y_n$.

#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: (center, center, center, center),
  stroke: 0.4pt,
  table.header([$n$], [$t_n$], [$y_n$], [$y(t_n)$]),
  [0], [1], [3], [3],
  [1], [1.5], [6], [8.15],
  [2], [2], [12], [22.2],
  [3], [2.5], [24], [60.3],
  [4], [3], [48], [163.8],
  [5], [3.5], [96], [445],
  [6], [4], [192], [1210],
)

For the same time ($t = 4$) we have less error due to smaller $h$!

Note: when implementing, don't simplify / specialize the F.E. rule. Instead leave $f$ as a black box for generality.

== ODE System Example

A particle with position $(x, y)$ obeys $x'(t) = -y(t)$ with $x(t_0) = 2$ and $t_0 = 2$, and $y'(t) = x(t)$ with $y(t_0) = 0$.

Solve 3 steps with $h = 2$.

In vector form we have
$ mat(x(t); y(t))' = mat(-y(t); x(t)) $

Generic F.E. is $y_(n+1) = y_n + h f(t_n, y_n)$. Applied to this problem, we get
$ mat(x_(n+1); y_(n+1)) = mat(x_n; y_n) + 2 mat(-y_n; x_n) = mat(x_n - 2 y_n; y_n + 2 x_n) $

#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: (center, center, center, center),
  stroke: 0.4pt,
  table.header([$n$], [$t_n$], [$x_n$], [$y_n$]),
  [0], [2], [2], [0],
  [1], [4], [2], [4],
  [2], [6], [-6], [8],
  [3], [8], [-22], [-4],
)

Step 1:
$ mat(x_1; y_1) = mat(x_0 - 2 y_0; y_0 + 2 x_0) = mat(2 - 2(0); 0 + 2(2)) = mat(2; 4) $

Step 2:
$ mat(x_2; y_2) = mat(x_1 - 2 y_1; y_1 + 2 x_1) = mat(2 - 2(4); 4 + 2(2)) = mat(-6; 8) $

Try the next step: applying the same rule once more gives
$ mat(x_3; y_3) = mat(x_2 - 2 y_2; y_2 + 2 x_2) = mat(-6 - 2(8); 8 + 2(-6)) = mat(-22; -4) $

This is the $n = 3$ row in the table above.

== Deriving Forward Euler Two Ways

=== Approach \#1: Approximate the derivative $y'$ using a "finite difference"

ODE form: $y'(t) = f(t, y(t))$.

Finite difference approximation of $y'$ gives $y'(t_n) approx (y_(n+1) - y_n)/(t_(n+1) - t_n)$, where $t_(n+1) - t_n = h$.

So $y'(t_n) approx (y_(n+1) - y_n)/h = f(t_n, y_n)$.

Rearrange to get F.E.:
$ y_(n+1) = y_n + h f(t_n, y_n) $

=== Approach \#2: Use a Taylor series and truncate (drop) higher order terms

Standard Taylor series is
$ f(x) = f(a) + f'(a)(x - a) + (f''(a)(x - a)^2)/(2!) + (f'''(a)(x - a)^3)/(3!) + dots $

We want to approximate $y(t_(n+1))$ based on $t_n$ information, so $f -> y$, $a -> t_n$, $x -> t_(n+1)$, and hence
$ y(t_(n+1)) = y(t_n) + y'(t_n)(t_(n+1) - t_n) + (y''(t_n)(t_(n+1) - t_n)^2)/2 + (y'''(t_n)(t_(n+1) - t_n)^3)/6 + dots $

Or, in terms of $h$:
$ y(t_(n+1)) = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + h^3/6 y'''(t_n) + dots $

since $t_(n+1) - t_n = h$.

Assume that terms of order $h^2$ and higher will be small as $h -> 0$, so drop them, and replace $y'$ with an evaluation of $f$, gives F.E.:
$ y(t_(n+1)) approx y_(n+1) = y_n + h f(t_n, y_n) $

== Error of Forward Euler

F.E. is $y_(n+1) = y_n + h f(t_n, y_n)$.

Taylor series was
$ y(t_(n+1)) = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + h^3/6 y'''(t_n) + dots $

The error for one step is the difference between these, assuming exact data at time $t_n$, i.e. $y_n = y(t_n)$. In that case, F.E. becomes
$ y_(n+1) = y(t_n) + h f(t_n, y(t_n)) $
$ = y(t_n) + h y'(t_n) $

The difference is
$ y_(n+1) - y(t_(n+1)) = -h^2/2 y''(t_n) + O(h^3) = O(h^2) $

This is the local truncation error (LTE).

As $h$ decreases the error (for one step) decreases quadratically.

(See course notes appendix for Big-O review.)

= Lecture 8: Trapezoidal Rule and Improved Euler

Source: Notes_ODE_Lecture_08.pdf, 4 pages.

== Deriving Trapezoidal Rule

The Taylor series is
$ y(t_(n+1)) = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + O(h^3) $

We approximate $y''(t)$ as $(y'(t_(n+1)) - y'(t_n))/h + O(h)$ and plug in:
$ y(t_(n+1)) = y(t_n) + h y'(t_n) + h^2/2 ((y'(t_(n+1)) - y'(t_n))/h + O(h)) + O(h^3) $

Simplify:
$ y(t_(n+1)) = y(t_n) + h/2 (y'(t_n) + y'(t_(n+1))) + O(h^3) $

Since $y'(t) = f(t, y(t))$, we find
$ y(t_(n+1)) = y(t_n) + h/2 [f(t_n, y(t_n)) + f(t_(n+1), y(t_(n+1)))] + O(h^3) $

The bracketed part is the trapezoidal (rule), and $O(h^3)$ is the error.

This suggests the trapezoidal scheme:
$ y_(n+1) = y_n + h/2 [f(t_n, y_n) + f(t_(n+1), y_(n+1))] $

== Deriving Improved / Modified Euler

Trapezoidal was
$ y(t_(n+1)) = y(t_n) + h/2 [f(t_n, y(t_n)) + f(t_(n+1), y(t_(n+1)))] + O(h^3) $

Forward Euler had
$ y(t_(n+1)) = y(t_n) + h f(t_n, y(t_n)) + O(h^2) $

Let $y^*_(n+1) = y(t_n) + h f(t_n, y(t_n))$, so this step has error $y(t_(n+1)) - y^*_(n+1) = O(h^2)$.

Taylor expanding $f$ at $y^*_(n+1)$ gives
$ f(t_(n+1), y(t_(n+1))) = f(t_(n+1), y^*_(n+1)) + (partial f)/(partial y)(t_(n+1), y^*_(n+1)) (y(t_(n+1)) - y^*_(n+1)) + O((y(t_(n+1)) - y^*_(n+1))^2) $

The middle term is $O(h^2)$ and the last term is $O(h^4)$, so $f(t_(n+1), y(t_(n+1))) = f(t_(n+1), y^*_(n+1)) + O(h^2)$.

Using this approximate end-of-step slope in the trapezoidal expression gives:
$ y(t_(n+1)) = y(t_n) + h/2 (f(t_n, y(t_n)) + f(t_(n+1), y^*_(n+1)) + O(h^2)) + O(h^3) $
$ = y(t_n) + h/2 (f(t_n, y(t_n)) + f(t_(n+1), y^*_(n+1))) + O(h^3) $

The bracketed part is Improved Euler, and $O(h^3)$ is the error.

Improved Euler has local truncation error (LTE) $O(h^3)$, like trapezoidal (but different error coefficients).

== Improved Euler Example

IVP: $x'(t) = -y(t)$ with $x(t_0) = 2$ and $t_0 = 0$, and $y'(t) = x(t)$ with $y(t_0) = 0$.

Apply improved Euler with $h = 2$ for 2 steps.

I.E. general form:
$ y^*_(n+1) = y_n + h f(t_n, y_n) $
$ y_(n+1) = y_n + h/2 [f(t_n, y_n) + f(t_(n+1), y^*_(n+1))] $

So for this problem:

"F.E." step:
$ mat(x^*_(n+1); y^*_(n+1)) = mat(x_n; y_n) + 2 mat(-y_n; x_n) = mat(x_n - 2 y_n; y_n + 2 x_n) $

"Trapezoidal" step:
$ mat(x_(n+1); y_(n+1)) = mat(x_n; y_n) + 2/2 mat(-y_n - y^*_(n+1); x_n + x^*_(n+1)) = mat(x_n - y_n - y^*_(n+1); y_n + x_n + x^*_(n+1)) $

Apply to our IVP.

Step 1: $mat(x^*_1; y^*_1) = mat(x_0 - 2 y_0; y_0 + 2 x_0) = mat(2; 4)$, then $mat(x_1; y_1) = mat(x_0 - y_0 - y^*_1; y_0 + x_0 + x^*_1) = mat(2 - 0 - 4; 0 + 2 + 2) = mat(-2; 4)$.

Step 2: $mat(x^*_2; y^*_2) = mat(x_1 - 2 y_1; y_1 + 2 x_1) = mat(-10; 0)$, then $mat(x_2; y_2) = mat(x_1 - y_1 - y^*_2; y_1 + x_1 + x^*_2) = mat(-6; -8)$.

#table(
  columns: (auto, auto, auto, auto, auto, auto),
  inset: 5pt,
  align: (center, center, center, center, center, center),
  stroke: 0.4pt,
  table.header([$n$], [$t_n$], [$x_n$], [$y_n$], [$x^*_n$], [$y^*_n$]),
  [0], [0], [2], [0], [—], [—],
  [1], [2], [-2], [4], [2], [4],
  [2], [4], [-6], [-8], [-10], [0],
)

(The $n = 0$ predictor entries are crossed out in the notes: there is no predictor step at $n = 0$.)

== Trapezoidal Example

Generic trapezoidal is $y_(n+1) = y_n + h/2 (f(t_n, y_n) + f(t_(n+1), y_(n+1)))$.

For this problem, we get (for $h = 2$):
$ mat(x_(n+1); y_(n+1)) = mat(x_n; y_n) + 2/2 [mat(-y_n; x_n) + mat(-y_(n+1); x_(n+1))] = mat(x_n - y_n - y_(n+1); y_n + x_n + x_(n+1)) $

This is a (linear) system of equations to solve per time step, since trapezoidal is implicit.
$ mat(x_(n+1) + y_(n+1); -x_(n+1) + y_(n+1)) = mat(x_n - y_n; x_n + y_n) $

or, in matrix form,
$ mat(1, 1; -1, 1) mat(x_(n+1); y_(n+1)) = mat(x_n - y_n; x_n + y_n) $

i.e. $A x = b$.

For other ODE problems, the system could be nonlinear, hence more costly / hard to solve. (We won't consider such problems.)

= Lecture 9: Backwards Euler and Converting Higher-Order ODEs

Source: Notes_ODE_Lecture_09.pdf, 3 pages.

== Deriving Backwards Euler via Interpolation

Fit a Lagrange polynomial $p(t)$ to $(t_n, y_n)$ and $(t_(n+1), y_(n+1))$:
$ p(t) = y_n ((t - t_(n+1))/(t_n - t_(n+1))) + y_(n+1) ((t - t_n)/(t_(n+1) - t_n)) $

The two fractions are $L_1(t)$ and $L_2(t)$ respectively. That is,
$ p(t) = (y_n)/(-h) (t - t_(n+1)) + (y_(n+1))/h (t - t_n) $

Differentiate wrt $t$: $p'(t) = (y_(n+1) - y_n)/h$, given the line's slope.

We require it to match the endpoint's slope, given by $f(t_(n+1), y_(n+1))$:
$ (y_(n+1) - y_n)/h = f(t_(n+1), y_(n+1)) => y_(n+1) = y_n + h f(t_(n+1), y_(n+1)) $

This is Backwards (implicit) Euler (AKA BDF1).

== Converting a 4th Order ODE to a 1st Order System

Convert $y^((4))(t) - 3 y'(t) y'''(t) + sin(t y''(t)) - 7 t (y(t))^2 = e^t$ to 1st order form.

Introduce new variables $y_i = y^((i-1))$ for $i = 1$ to $4$: $y_1(t) = y(t)$, $y_2(t) = y'(t)$, $y_3(t) = y''(t)$, and $y_4(t) = y'''(t)$. (Names of these variables don't particularly matter.)

Plug into ODE to get one first order equation:
$ y'_4(t) = 3 y_2(t) y_4(t) - sin(t y_3(t)) + 7 t (y_1(t))^2 + e^t $

Add the relationships between the new variables: $y'_3(t) = y_4(t)$, $y'_2(t) = y_3(t)$, and $y'_1(t) = y_2(t)$.

This gives a system of four 1st order ODEs that our existing timestepping schemes can handle.

Extra problem: convert $x''(t) + y'(t) x(t) + 2 t = 0$ and $y''(t) + (y(t))^2 x(t) + t = 0$ to first order form. You should get a system of four equations.

== 2nd Order System Example

This page is a separate worked solution (lined paper, timestamped October 15, 2018, 11:08 AM) of the extra problem above.

Convert $x''(t) + y'(t) x(t) + 2 t = 0$ and $y''(t) + (y(t))^2 x(t) = 0$ to 1st order.

Introduce variables $x_i = x^((i-1))$ and $y_i = y^((i-1))$ for $i = 1$ to $2$: $x_1(t) = x(t)$, $x_2(t) = x'(t)$, $y_1(t) = y(t)$, and $y_2(t) = y'(t)$.

Plugging in we find $x'_2(t) = -y_2(t) x_1(t) - 2 t$ and $y'_2(t) = -[y_1(t)]^2 x_1(t)$, and relationships between new variables give $x'_1(t) = x_2(t)$ and $y'_1(t) = y_2(t)$. Together these are 4 1st order equations.

Vector form: with $vec(z) = mat(x_1; x_2; y_1; y_2)$,
$ mat(x_1(t); x_2(t); y_1(t); y_2(t))' = mat(x_2(t); -y_2(t) x_1(t) - 2 t; y_2(t); -[y_1(t)]^2 x_1(t)) $

i.e. $vec(z)'(t) = vec(f)(t, vec(z))$.

[Transcriber note: the extra problem as stated on the previous page has $+ t$ in the second equation, $y''(t) + (y(t))^2 x(t) + t = 0$, but this worked solution treats it as $y''(t) + (y(t))^2 x(t) = 0$ — the $+ t$ term does not appear in $y'_2(t)$ or in the vector form above. Both are reproduced exactly as written in the notes.]

= Lecture 10: Stability and Truncation Error

Source: Notes_ODE_Lecture_10.pdf, 5 pages.

== Stability Analysis of Forward Euler

F.E. rule is $y_(n+1) = y_n + h f(t_n, y_n)$.

Test equation is $y'(t) = -lambda y(t)$ for $lambda > 0$.

Applying F.E. to test equation gives $y_(n+1) = y_n + h(-lambda y_n) = y_n (1 - h lambda)$.

This has closed form $y_n = y_0 (1 - h lambda)^n$.

The true solution has $y(t) = y_0 e^(-lambda t)$, decaying to zero. F.E. solution goes to zero only when $|1 - h lambda| < 1$, or $-1 < 1 - h lambda < 1$.

Left side says $-1 < 1 - h lambda$, or $h < 2/lambda$. Right side says $1 - h lambda < 1$, or $-h lambda < 0$, or $h > 0$.

Hence numerical solution decays to $0$ when $0 < h < 2/lambda$. Otherwise it "blows up" (unstable).

If we perturb the initial conditions with error $epsilon_0$, how does it behave? With $y^((p))_0 = y_0 + epsilon_0$, we get $y^((p))_n = (y_0 + epsilon_0)(1 - h lambda)^n$. So error is $epsilon_n = y^((p))_n - y_n = epsilon_0 (1 - h lambda)^n$. So the error has the same behavior: blows up for $h > 2/lambda$.

We say forward Euler is "conditionally stable" — it is stable when $h$ satisfies the stability condition we derived.

== Stability of Backwards Euler

B.E. is $y_(n+1) = y_n + h f(t_(n+1), y_(n+1))$.

Test eq'n is: $y'(t) = -lambda y(t)$ for $lambda > 0$.

Applying B.E. gives $y_(n+1) = y_n + h(-lambda y_(n+1)) = y_n - h lambda y_(n+1)$.

Rearranging gives $y_(n+1) = y_n/(1 + h lambda)$, with closed form $y_n = y_0/(1 + h lambda)^n$.

Since $h > 0$ and $lambda > 0$, the values decrease in magnitude as $n -> infinity$, for any (positive) timestep.

By the same logic as for F.E. we find the error / perturbation also follows the same form: $epsilon_n = epsilon_0/(1 + h lambda)^n$.

So B.E. is "unconditionally stable".

Generally, implicit schemes are more stable than explicit ones, at the cost of a (potentially expensive) solve.

Note: stability does not imply accuracy! Large timesteps still usually induce large (truncation) error.

== Stability of Improved Euler

Imp. Euler:
$ y^*_(n+1) = y_n + h f(t_n, y_n) $
$ y_(n+1) = y_n + h/2 [f(t_n, y_n) + f(t_(n+1), y^*_(n+1))] $

Plug in test equation:
$ y^*_(n+1) = y_n + h(-lambda y_n) $
$ y_(n+1) = y_n + h/2 (-lambda y_n - lambda y^*_(n+1)) $

Call these (1) and (2). Plug (1) into (2):
$ y_(n+1) = y_n - (h lambda)/2 y_n - (h lambda)/2 (y_n - h lambda y_n) $
$ = y_n - h lambda y_n + (h^2 lambda^2)/2 y_n $
$ = y_n (1 - h lambda + (h^2 lambda^2)/2) $

Closed form is $y_n = y_0 (1 - h lambda + (h^2 lambda^2)/2)^n$, and error will likewise follow $epsilon_n = epsilon_0 (1 - h lambda + (h^2 lambda^2)/2)^n$.

So stable when $|1 - h lambda + (h^2 lambda^2)/2| < 1$.

After some algebra, this yields $0 < h < 2/lambda$ for stability. Same as F.E.!

== Truncation Error of Trapezoidal

Trapezoidal is $y_(n+1) = y_n + h/2 (f(t_n, y_n) + f(t_(n+1), y_(n+1)))$.

1) Replace RHS quantities with exact counterparts:
$ y_(n+1) = y(t_n) + h/2 (y'(t_n) + y'(t_(n+1))) $

2) Taylor expand RHS quantities about time $t_n$:
$ y'(t_(n+1)) = y'(t_n) + h y''(t_n) + h^2/2 y'''(t_n) + O(h^3) $

Plug in:
$ y_(n+1) = y(t_n) + h/2 [y'(t_n) + y'(t_n) + h y''(t_n) + h^2/2 y'''(t_n) + O(h^3)] $
$ = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + h^3/4 y'''(t_n) + O(h^4) $

3) Write down exact Taylor series for $y(t_(n+1))$:
$ y(t_(n+1)) = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + h^3/6 y'''(t_n) + O(h^4) $

4) The difference is
$ y(t_(n+1)) - y_(n+1) = [1/6 - 1/4] h^3 y'''(t_n) + O(h^4) $
$ = -1/12 h^3 y'''(t_n) + O(h^4) $
$ = O(h^3) $

== Truncation Error of BDF2

BDF2 is $y_(n+1) = 4/3 y_n - 1/3 y_(n-1) + (2 h)/3 f(t_(n+1), y_(n+1))$.

1) Replace RHS data with exact versions:
$ y_(n+1) = 4/3 y(t_n) - 1/3 y(t_(n-1)) + (2 h)/3 y'(t_(n+1)) $

2) Taylor expansions on RHS:
$ y'(t_(n+1)) = y'(t_n) + h y''(t_n) + h^2/2 y'''(t_n) + O(h^3) $
$ y(t_(n-1)) = y(t_n) - h y'(t_n) + h^2/2 y''(t_n) - h^3/6 y'''(t_n) + O(h^4) $

Careful of "backwards in time" expansion for $t_(n-1)$. (I stopped the expansions so they lead to matching $O(h^4)$ terms in the result.)

Plug in:
$ y_(n+1) = 4/3 y(t_n) - 1/3 (y(t_n) - h y'(t_n) + h^2/2 y''(t_n) - h^3/6 y'''(t_n) + O(h^4)) $
$ + (2 h)/3 (y'(t_n) + h y''(t_n) + h^2/2 y'''(t_n) + O(h^3)) $

Simplify:
$ y_(n+1) = 4/3 y(t_n) - 1/3 y(t_n) + h/3 y'(t_n) - h^2/6 y''(t_n) + h^3/18 y'''(t_n) $
$ + 2/3 h y'(t_n) + 2/3 h^2 y''(t_n) + 2/6 h^3 y'''(t_n) + O(h^4) $
$ = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + (7 h^3)/18 y'''(t_n) + O(h^4) $

3) True Taylor series:
$ y(t_(n+1)) = y(t_n) + h y'(t_n) + h^2/2 y''(t_n) + h^3/6 y'''(t_n) + O(h^4) $

4) Error:
$ y(t_(n+1)) - y_(n+1) = [1/6 - 7/18] h^3 y'''(t_n) + O(h^4) $
$ = -2/9 h^3 y'''(t_n) + O(h^4) = O(h^3) $

= Lecture 11a: Adaptive Time Stepping

Source: Notes_ODE_Lecture_11a.pdf, 2 pages.

== Adaptive Time Stepping

Key idea: run 2 methods simultaneously with different truncation error orders.

e.g. 1) $y^A_(n+1) = <"method A"> $ with $O(h^4)$; 2) $y^B_(n+1) = <"method B"> $ with $O(h^5)$.

Approximate the error as $"err" = |y^A_(n+1) - y^B_(n+1)|$.

If $"err" >$ a user-chosen threshold, reduce $h$ (e.g. by $1/2$) and recompute the step again, repeating until the bound / tolerance is satisfied.

Q: Is this reasonable? Why?

Observe that $y^A_(n+1) = y(t_(n+1)) + O(h^p) = y(t_(n+1)) + C h^p + O(h^(p+1))$ for some values of $C$ and $p$.

If B is one order more accurate, $O(h^(p+1))$, then $y^B_(n+1) = y(t_(n+1)) + O(h^(p+1))$.

Method A's true error is $|y^A_(n+1) - y(t_(n+1))| = C h^p + O(h^(p+1))$. Our estimated error is $|y^A_(n+1) - y^B_(n+1)| = C h^p + O(h^(p+1))$ also!

Therefore the dominant (lowest order) component of the error matches!

So our error estimate is a decent approximation, to use to adjust $h$.

== Predicting a Good (Next) Step Size

We can estimate the error coefficient $C$ as $C approx |y^A_(n+1) - y^B_(n+1)| / (h_"old")^p$, where $h_"old"$ is the most recent timestep size.

If $C$ changes slowly in time, we can estimate the next step error as $"err"_"next" = |y^A_(n+2) - y(t_(n+2))| approx C (h_"new")^p$, where $h_"new"$ is the next step size to be determined.

Plug in for $C$ to get $"err"_"next" approx (|y^A_(n+1) - y^B_(n+1)|)/(h_"old")^p (h_"new")^p = (h_"new"/h_"old")^p |y^A_(n+1) - y^B_(n+1)|$.

Given a desired error tolerance "tol", set $"err"_"next" = "tol"$ and solve for $h_"new"$:
$ h_"new" = h_"old" ("tol" / |y^A_(n+1) - y^B_(n+1)|)^(1/p) $

To (roughly!) compensate for our approximations, we may be conservative by scaling tol down by some factor $alpha$, e.g. $alpha = 1/2$ or $alpha = 3/4$.

This will allow stepsize to grow larger again when it is likely safe to do so.

= Lecture 12: Fourier Coefficients, the IDFT, and Roots of Unity

== Determining coefficient $a_l$ (for integer $l > 0$)

Again start with

$
  f(t) = a_0 + sum_(k=1)^infinity a_k cos(k t) + sum_(k=1)^infinity b_k sin(k t)
$

Multiply by $cos(l t)$ and integrate over $[0, 2 pi]$:

$
  integral_0^(2 pi) f(t) cos(l t) d t
  = integral_0^(2 pi) a_0 cos(l t) d t
  + sum_(k=1)^infinity a_k integral_0^(2 pi) cos(k t) cos(l t) d t
  + sum_(k=1)^infinity b_k integral_0^(2 pi) sin(k t) cos(l t) d t
$

The first integral is $0$, and the $sin$–$cos$ integral is $0$ (both are crossed out in the notes).

Use one more identity:

$
  integral_0^(2 pi) cos(k t) cos(l t) d t = 0 quad "if" quad k != l
$

So, only the $k = l$ case of the summation remains, the rest are zero! Hence

$
  integral_0^(2 pi) f(t) cos(l t) d t
  = a_l integral_0^(2 pi) cos^2 (l t) d t
  = a_l pi
$

and therefore

$
  a_l = 1/pi integral_0^(2 pi) f(t) cos(l t) d t
$

== Deriving (Inverse) Discrete Fourier Transform expression

Our approximation is

$
  f(t) = sum_(k=-N/2+1)^(N/2) c_k exp((2 pi i k t)/T)
$

For the $n$th discrete point, $t_n = (n T)/N$, so the relation is

$
  f_n = sum_(k=-N/2+1)^(N/2) c_k exp((2 pi i k t_n)/T)
      = sum_(k=-N/2+1)^(N/2) c_k exp((2 pi i k n T)/(T N))
$

For convenience we prefer to transform this into a sum over $0, dots, N-1$ instead. Split it up:

$
  f_n = sum_(k=0)^(N/2) c_k exp((i 2 pi n k)/N)
      + sum_(k=-N/2+1)^(-1) c_k exp((i 2 pi n k)/N)
$

Apply a change of variables $j = N + k$ on the 2nd term.

$
  sum_(k=-N/2+1)^(-1) c_k exp((i 2 pi n k)/N)
  = sum_(j=N/2+1)^(N-1) c_(j-N) exp((i 2 pi n (j-N))/N)
  = sum_(j=N/2+1)^(N-1) c_(j-N) exp((i 2 pi n j)/N) exp((-i 2 pi n N)/N)
$

The factor $exp((-i 2 pi n N)/N)$ is $1$ (braced in the notes). The previous step used $exp(-i 2 pi n) = cos(2 pi n) - i sin(2 pi n) = 1$ for any integer $n$. [Diagram: the unit circle, with $theta = 2 pi n$ and $e^(i theta) = 1$ at the point $(1, 0)$.]

Next we define our $c_j$ outside the range $[-N/2+1, N/2]$ to be periodic, that is $c_(j plus.minus N) = c_j$. Then we have

$
  sum_(j=N/2+1)^(N-1) c_(j-N) exp((i 2 pi n j)/N)
  = sum_(j=N/2+1)^(N-1) c_j exp((i 2 pi n j)/N)
$

Finally, plug this back into our $f_n$ expression.

$
  f_n = sum_(k=0)^(N/2) c_k exp((i 2 pi n k)/N)
      + sum_(j=N/2+1)^(N-1) c_j exp((i 2 pi n j)/N)
      = sum_(k=0)^(N-1) c_k exp((i 2 pi n k)/N)
$

by re-combining the sums.

These $c_k$ are our $N$ discrete Fourier coefficients for the $N$ input points $f_n$. We rename them as $F_k$ to arrive at our final notation for the IDFT.

$
  f_n = sum_(k=0)^(N-1) F_k exp((i 2 pi n k)/N)
      = sum_(k=0)^(N-1) F_k W^(n k)
$

where we also define $W = exp((i 2 pi)/N)$.

== Visualizing Roots of Unity

Each $N$th root gives a point on the unit circle in the complex plane.

Why a unit circle? $e^(i theta) = cos theta + i sin theta$.

Modulus $|W^k| = 1$ since $sqrt(cos^2 theta + sin^2 theta) = 1$ from trig. [Diagram: the unit circle in the complex plane, with the point $e^(i theta)$ at angle $theta$, horizontal coordinate $cos theta$ and vertical coordinate $sin theta$.]

For example, $N = 3$, cube roots of unity:

$
  W^k = exp((2 pi i k)/3)
$

For $k = 0$ to $3$ we see what $e^(i theta) = cos theta + i sin theta$ gives.

- $k = 0$ or $3$: $exp(0) = exp(2 pi i) = 1 + 0 i$
- $k = 1$: $exp((2 pi i)/3) = -1/2 + i sqrt(3)/2$
- $k = 2$: $exp((4 pi i)/3) = -1/2 - i sqrt(3)/2$

[Diagram: the unit circle with $k = 0$ and $k = 3$ at $(1, 0)$, $k = 1$ in the upper-left quadrant, and $k = 2$ in the lower-left quadrant.]

Cubing (raising to 3rd power) any of these makes the angle (a multiple of) $2 pi$, so the value is $1$.

$k$ can also be higher, or negative, but we will still get the same $3$ points on the circle.

= Lecture 13: Orthogonality, the DFT, and Worked Examples

== Orthogonality Identity Derivation

Identity is

$
  sum_(j=0)^(N-1) W^(j k) W^(-j l)
  = sum_(j=0)^(N-1) W^(j (k-l))
  = N delta_(k, l)
$

Derivation: Two cases to consider: (1) $k = l$, (2) $k != l$. Assume $k, l$ are integers in $[0, N-1]$.

(1) For $k = l$:

$
  sum_(j=0)^(N-1) W^(j (0)) = sum_(j=0)^(N-1) 1 = N
$

(2) For $k != l$, observe that $x^N - 1 = (x - 1) (x^(N-1) + x^(N-2) + dots.c + x + 1)$, so

$
  sum_(j=0)^(N-1) x^j = (x^N - 1)/(x - 1) quad "(geometric series)"
$

Apply to our expression:

$
  sum_(j=0)^(N-1) W^(j (k-l))
  = sum_(j=0)^(N-1) (W^(k-l))^j
  = ((W^(k-l))^N - 1)/(W^(k-l) - 1)
  = 0. quad "Why?"
$

Since $k != l$, the numerator is $0$. $(W^(k-l))^N = 1$ since $W$ is an $N$th root of unity, $W^N = 1 = (W^N)^(k-l)$. Therefore

$
  sum_(j=0)^(N-1) W^(j (k-l)) = (1 - 1)/(W^(k-l) - 1) = 0 quad "for" quad k != l.
$

== Determining $F_k$ coefficients (DFT)

Similar to the continuous case, use orthogonality to isolate each Fourier coefficient, $F_k$.

We have $f_n = sum_(j=0)^(N-1) F_j W^(n j)$ (inverse Discrete Fourier Transform).

To get the $k$th coefficient, multiply by $W^(-n k)$ and sum from $0$ to $N-1$:

$
  sum_(n=0)^(N-1) f_n W^(-n k)
  = sum_(n=0)^(N-1) sum_(j=0)^(N-1) F_j W^(n j) W^(-n k)
$

Combine exponents and rearrange sums:

$
  = sum_(j=0)^(N-1) F_j sum_(n=0)^(N-1) W^(n (j-k))
$

Apply the orthogonality identity:

$
  = sum_(j=0)^(N-1) F_j N delta_(j, k)
$

All but the $k$th term of this sum give $0$:

$
  = F_k dot N
$

Therefore

$
  F_k = 1/N sum_(n=0)^(N-1) f_n W^(-n k)
$

is our Discrete Fourier Transform.

Given data $f_n$ (for $n = 0$ to $N-1$) we can find the corresponding $F_k$ coefficients (for $k = 0$ to $N-1$).

== IDFT Example

$F = [-2, 2+i, -2, 2-i]$. Find $f_n$ for $n = 0$ to $3$.

$N = 4$, $W = e^((2 pi i)/N) = e^((2 pi i)/4) = e^((pi i)/2) = cos(pi/2) + i sin(pi/2)$.

[Diagram: the unit circle with $W^0 = W^4 = 1$, $theta = 0, 2 pi$; $W^1 = i$, $theta = pi/2$; $W^2 = -1$, $theta = pi$; $W^3 = -i$, $theta = (3 pi)/2$.]

IDFT formula:

$
  f_n = sum_(k=0)^(N-1) F_k W^(n k)
$

- $n = 0$: $f_0 = sum_(k=0)^3 F_k W^0 = sum_(k=0)^3 F_k = (-2) + (2+i) + (-2) + (2-i) = 0$
- $n = 1$:
  $
    f_1 = sum_(k=0)^3 F_k W^k
        = (-2) W^0 + (2+i) W^1 + (-2) W^2 + (2-i) W^3
  $
  $
        = (-2)(1) + (2+i)(i) + (-2)(-1) + (2-i)(-i)
        = -2 + 2i - 1 + 2 - 2i - 1
        = -2
  $
- $n = 2$:
  $
    f_2 = sum_(k=0)^3 F_k W^(2 k)
        = (-2) W^0 + (2+i) W^2 + (-2) W^4 + (2-i) W^6
  $
  $
        = (-2)(1) + (2+i)(-1) + (-2)(1) + (2-i)(-1)
        = -8
  $
- $n = 3$: $f_3 = 2$ (Left as exercise.)

== DFT of a cosine wave

$f_n = cos((2 pi n)/N)$ for $n = 0$ to $N-1$.

DFT is $F_k = 1/N sum_(n=0)^(N-1) cos((2 pi n)/N) W^(-n k)$.

Use Euler's formula, we had $cos theta = (e^(i theta) + e^(-i theta))/2$, so

$
  F_k = 1/N sum_(n=0)^(N-1) 1/2 (e^((i 2 pi n)/N) + e^((-i 2 pi n)/N)) W^(-n k)
$

Then since $W = e^((i 2 pi)/N)$, ...

$
  = 1/(2 N) sum_(n=0)^(N-1) (W^n + W^(-n)) W^(-n k)
  = 1/(2 N) sum_(n=0)^(N-1) (W^(n (1-k)) + W^(-n (1+k)))
$

Multiply the 2nd term by $1 = W^(N n)$ to adjust the exponent...

$
  = 1/(2 N) sum_(n=0)^(N-1) (W^(n (1-k)) + W^(+n (N-1-k)))
  = 1/(2 N) (N delta_(1, k) + N delta_(N-1, k))
$

using the orthogonality identity.

$
  F_k = delta_(1, k)/2 + delta_(N-1, k)/2
      = 1/2 quad "for" quad k = 1, N-1, quad
        0 quad "otherwise"
$

= Lecture 14: Periodicity, Conjugate Symmetry, and the FFT Derivation

== $F_k$ are periodic (& doubly-infinite)

Given $F_k$ for integers $k in [0, N-1]$, then for integers $k in (-infinity, infinity)$, $F_k$ is one of the existing values.

We can express arbitrary $k$ as $k = m N + p$ for $p in [0, N-1]$, that is $k equiv p (mod N)$.

Then

$
  W^(-k) = e^((-i 2 pi (m N + p))/N)
         = e^(-i 2 pi m) e^((-i 2 pi p)/N)
         = W^(-p)
$

where $e^(-i 2 pi m) = 1$ (crossed out in the notes). So

$
  F_k = 1/N sum_(n=0)^(N-1) f_n W^(-n k)
      = 1/N sum_(n=0)^(N-1) f_n W^(-n p)
      = F_p
$

where the middle sum is the definition of the DFT for $F_p$ (braced in the notes).

== Conjugate Symmetry

If $f_n$ are all real then $F_k = overline(F_(N-k))$ (for $F = "DFT"(f)$).

We'll use 3 facts:

(1) $W^(N-k) = e^((2 pi i (N-k))/N) = e^(2 pi i) e^((-2 pi i k)/N) = W^(-k)$, where $e^(2 pi i) = 1$ (crossed out in the notes).

(2) Since $e^(i theta) = cos theta + i sin theta$ and $e^(-i theta) = cos theta - i sin theta$, we observe $overline(e^(i theta)) = e^(-i theta)$ (i.e. they are conjugates, since the sign of the imaginary part is flipped) and likewise $overline(W^j) = W^(-j)$.

(3) For real $x$, we know $x = overline(x)$, since the imaginary part is $0$.

Now, by the definition of the DFT,

$
  overline(F_(N-k))
  = overline(1/N sum_(n=0)^(N-1) f_n W^(-n (N-k)))
  = 1/N sum_(n=0)^(N-1) f_n overline(W^(-n (N-k)))
$

by (3), since $1/N$ and $f_n$ are real.

$
  = 1/N sum_(n=0)^(N-1) f_n overline(W^(-n (-k))) quad "by (1)"
  = 1/N sum_(n=0)^(N-1) f_n W^(-n k) quad "by (2)"
  = F_k quad "by definition of DFT."
$

== IDFT example revisited

$F = [-2, 2+i, -2, 2-i]$. Find $f$.

$
  f = M^(-1) F = N overline(M)^T F
$

Column $k$ of $M$ is $1/N mat(W^0; W^(-k); W^(-2 k); dots.v; W^(-(N-1) k))$.

$
  = 4 dot (1/4 mat(
    W^0, W^0, W^0, W^0;
    W^0, W^(-1), W^(-2), W^(-3);
    W^0, W^(-2), W^(-4), W^(-6);
    W^0, W^(-3), W^(-6), W^(-9);
  ))^T mat(-2; 2+i; -2; 2-i)
$

$
  = mat(
    W^0, W^0, W^0, W^0;
    W^0, W^1, W^2, W^3;
    W^0, W^2, W^4, W^6;
    W^0, W^3, W^6, W^9;
  ) mat(-2; 2+i; -2; 2-i)
$

[Diagram: the unit circle with $W^0 = 1$, $W^1 = i$, $W^2 = -1$, $W^3 = -i$.]

$
  = mat(
    1, 1, 1, 1;
    1, i, -1, -i;
    1, -1, 1, -1;
    1, -i, -1, i;
  ) mat(-2; 2+i; -2; 2-i)
  = mat(0; -2; -8; 2)
$

(Same as before!)

== FFT Derivation

How can one DFT be written as 2 shorter DFTs?

$
  F_k = 1/N sum_(n=0)^(N-1) f_n W^(-n k)
      = 1/N sum_(n=0)^(N/2-1) f_n W^(-n k)
      + 1/N sum_(n=N/2)^(N-1) f_n W^(-n k)
$

(Assume $N$ is even.)

Reindex the 2nd sum using $m = n - N/2$:

$
  F_k = 1/N sum_(n=0)^(N/2-1) f_n W^(-n k)
      + 1/N sum_(m=0)^(N/2-1) f_(m+N/2) W^(-k (m + N/2))
$

Rename $m$ back to $n$ (substitute $n = m$):

$
  F_k = 1/N sum_(n=0)^(N/2-1) f_n W^(-n k)
      + 1/N sum_(n=0)^(N/2-1) f_(n+N/2) W^(-n k) W^(-(k N)/2)
$

Combine sums:

$
  F_k = 1/N sum_(n=0)^(N/2-1) (f_n + f_(n+N/2) W^(-(k N)/2)) W^(-n k)
$

Notice $W^(-(k N)/2) = (e^((2 pi i)/N))^(-(k N)/2) = e^(-pi i k) = (-1)^k$. [Diagram: the unit circle with $+1$ at $theta = 0, 2 pi$ and $-1$ at $theta = pi$.]

Hence two cases to treat: $k$ even ($+1$) and $k$ odd ($-1$).

Even: $F_k = F_(2 j) = 1/N sum_(n=0)^(N/2-1) (f_n + f_(n+N/2)) W^(-2 n j)$ for $j = 0$ to $N/2-1$.

Odd: $F_k = F_(2 j+1) = 1/N sum_(n=0)^(N/2-1) (f_n - f_(n+N/2)) W^(-n (2 j+1))$ for $j = 0$ to $N/2-1$,

$
  = 1/N sum_(n=0)^(N/2-1) [(f_n - f_(n+N/2)) W^(-n)] W^(-2 n j)
$

where $W^(-n)$ is the "twiddle factor" (braced in the notes).

Now define two new half-length vectors by

$
  g_n = 1/2 (f_n + f_(n+N/2)), quad
  h_n = 1/2 (f_n - f_(n+N/2)) W^(-n)
$

for $n = 0$ to $N/2-1$, and let $M = N/2$. Then we observe

$
  F_(2 j) = 2/N sum_(n=0)^(N/2-1) g_n W_N^(-2 n j)
          = 1/M sum_(n=0)^(M-1) g_n W_M^(-n j)
          = G_j
$

where the middle sum is $"DFT"(g)$ (braced in the notes), and

$
  F_(2 j+1) = 2/N sum_(n=0)^(N/2-1) h_n W_N^(-2 n j)
            = 1/M sum_(n=0)^(M-1) h_n W_M^(-n j)
            = H_j
$

where the middle sum is $"DFT"(h)$ (braced in the notes), where we defined $W_N = e^((2 pi i)/N)$ and $W_M = e^((2 pi i)/M)$, so that $W_M = W_N^2$ (since $N = 2 M$).

Thus we have rewritten the entries of $F = "DFT"(f)$ as entries of 2 half-length vectors that are the DFTs of $g$ and $h$, i.e. $G$ and $H$.

= Lecture 15: Butterfly FFT Examples, Unscrambling, and Aliasing

== Butterfly FFT example

$
  f = mat(4; 3; 2; 1; 4; 3; 2; 1)
$

- $N = 8$ stage: split into $mat(4; 3; 2; 1)$ and $mat(0; 0; 0; 0)$.
- $N = 4$ stage: $mat(3; 2)$ and $mat(1; -i)$, with $mat(0; 0)$ and $mat(0; 0)$ below.
- $N = 2$ stage: $mat(2.5; 0.5)$ and $mat(0.5 - 0.5 i; 0.5 + 0.5 i)$, with $mat(0; 0)$, $mat(0; 0)$ below.
- Unscramble: $F = mat(2.5; 0; 0.5 - 0.5 i; 0; 0.5; 0; 0.5 + 0.5 i; 0)$.

Stage 1: $N = 8$, $W = e^((2 pi i)/8) = e^((pi i)/4)$. [Diagram: the unit circle divided into 8 equal parts.]

$g$: $1/2 mat(4; 3; 2; 1) + 1/2 mat(4; 3; 2; 1) = mat(4; 3; 2; 1)$.

$h$: Entries for $n = 0$ to $N/2-1 = 3$:

- $h_0 = 1/2 (4-4) W^0 = 0$
- $h_1 = 1/2 (3-3) W^(-1) = 0$
- $h_2 = 1/2 (2-2) W^(-2) = 0$
- $h_3 = 1/2 (1-1) W^(-3) = 0$

Therefore $h = mat(0; 0; 0; 0)$.

Stage 2: $N = 4$, $W = e^((2 pi i)/4) = e^((pi i)/2)$, $n = 0$ to $N/2-1 = 0$ to $1$.

Top vector:

- $g_0 = 1/2 (4+2) = 3$
- $g_1 = 1/2 (3+1) = 2$
- $g_"top" = mat(3; 2)$

- $h_0 = 1/2 (4-2) W^0 = 1$
- $h_1 = 1/2 (3-1) W^(-1) = 1/2 (2)(-i) = -i$
- $h_"top" = mat(1; -i)$

Bottom vector in Stage 2 is all zeros.

Stage 3: $N = 2$, $W = e^((2 pi i)/2) = e^(pi i)$, for $n = 0$ to $N/2-1 = 0$ to $1$.

Top pair:

- $g_0 = 1/2 (3+2) = 2.5$
- $h_0 = 1/2 (3-2) W^0 = 0.5$

Second pair:

- $g_0 = 1/2 (1 + (-i)) = 0.5 - 0.5 i$
- $h_0 = 1/2 (1 - (-i)) = 0.5 + 0.5 i$

Rest are zero.

== "Unscramble" stage

Original indices and bit-reversed indices:

#table(
  columns: (auto, auto, auto, auto),
  inset: 4pt,
  stroke: 0.4pt,
  align: (left, left, left, left),
  table.header([*Original index*], [*Binary*], [*Bit-reversed*], [*Value*]),
  [0], [$000$], [$000$], [0],
  [1], [$001$], [$100$], [4],
  [2], [$010$], [$010$], [2],
  [3], [$011$], [$110$], [6],
  [4], [$100$], [$001$], [1],
  [5], [$101$], [$101$], [5],
  [6], [$110$], [$011$], [3],
  [7], [$111$], [$111$], [7],
)

The scrambled vector $mat(2.5; 0.5; 0.5-0.5 i; 0.5+0.5 i; 0; 0; 0; 0)$ becomes, after unscrambling,

$
  F = mat(2.5; 0; 0.5-0.5 i; 0; 0.5; 0; 0.5+0.5 i; 0)
$

the final answer for $F$.

Notice conjugate symmetry due to input being real.

== Extra FFT Example (corrected)

$
  f = mat(2+i; 3; -2; 2 i)
  -> N = 4 ->
  mat(i/2; 3/2+i) "/" mat(2+i/2; -1-(3 i)/2)
  -> N = 2 ->
  mat(3/4+(3 i)/4; -3/4-i/4) "/" mat(1/2-i/2; 3/2+i)
  -> "Reorder" ->
  F = mat(3/4+(3 i)/4; 1/2-i/2; -3/4-i/4; 3/2+i)
$

Stage 1: $N = 4$, $W = e^((pi i)/2)$.

- $g_0 = 1/2 (2+i-2) = i/2$
- $g_1 = 1/2 (3+2 i) = 3/2+i$
- $h_0 = 1/2 (2+i+2) W^0 = 2+i/2$
- $h_1 = 1/2 (3-2 i) W^(-1) = (3/2-i)(-i) = -1-(3 i)/2$

Stage 2: $N = 2$, $W = e^(pi i)$.

Top:

- $g_0 = 1/2 (i/2 + 3/2 + i) = 3/4 + (3 i)/4$
- $h_0 = 1/2 (i/2 - 3/2 - i) W^0 = -3/4 - i/4$

Bottom:

- $g_0 = 1/2 (2 + i/2 - 1 - (3 i)/2) = 1/2 - i/2$
- $h_0 = 1/2 (2 + i/2 + 1 + (3 i)/2) = 3/2 + i$

Unscramble:

#table(
  columns: (auto, auto, auto, auto),
  inset: 4pt,
  stroke: 0.4pt,
  align: (left, left, left, left),
  table.header([*Original*], [*Binary*], [*New binary*], [*New index*]),
  [0], [$00$], [$00$], [0],
  [1], [$01$], [$10$], [2],
  [2], [$10$], [$01$], [1],
  [3], [$11$], [$11$], [3],
)

Therefore $F = mat(3/4+(3 i)/4; 1/2-i/2; -3/4-i/4; 3/2+i)$.

== Aliasing

Our Fourier series of a continuous signal was

$
  f(t) = sum_(k=-infinity)^infinity c_k e^((i 2 pi k t)/T)
$

for a period $T$.

If we sample this true signal at points $t_n = n Delta t = (n T)/N$, then

$
  f_n = f(t_n) = sum_(k=-infinity)^infinity c_k e^((i 2 pi k n)/N)
      = sum_(k=-infinity)^infinity c_k W^(n k)
$

This is exact for arbitrarily high frequencies. Therefore $c_k$ are the true Fourier series coefficients for $f$ since we allow $k in (-infinity, infinity)$.

Compare with our IDFT approximation:

$
  f_n = sum_(k=-N/2+1)^(N/2) F_k W^(n k)
$

i.e. $k in [-N/2+1, N/2]$ (same as $[0, N-1]$ by periodicity of $F_k$).

Here we have only $N$ coefficients $F_k$. How do $F_k$ and $c_k$ relate?

DFT gives $F_l = 1/N sum_(n=-N/2+1)^(N/2) f_n W^(-n l)$, by definition.

Plug in the true $f_n$ expansion in terms of $c_k$, to find a relation to $F_k$:

$
  F_l = 1/N sum_(n=-N/2+1)^(N/2) W^(-n l) sum_(k=-infinity)^infinity c_k W^(n k)
      = sum_(k=-infinity)^infinity c_k/N sum_(n=-N/2+1)^(N/2) W^(n (k-l))
$

The $W^(n (k-l))$ hints at using orthogonality. However, we need to adapt our identity to handle $k in (-infinity, infinity)$ instead of only $k in [0, N-1]$.

The new identity is:

$
  sum_(p=-N/2+1)^(N/2) W^(p (k-l))
  = N (delta_(k, l) + delta_(k, l+N) + delta_(k, l-N) + delta_(k, l+2 N) + delta_(k, l-2 N) + dots.c)
$

Why? When $l = k + j N$ (i.e. $l equiv k (mod N)$), then $W^(p (l-k)) = W^(p j N) = 1$ since $W$ is an $N$th root of unity.

With this extended orthogonality identity we have the DFT coefficients:

$
  F_l = sum_(k=-infinity)^infinity c_k/N dot N (delta_(k, l) + delta_(k, l+N) + delta_(k, l-N) + dots.c)
$

$
  F_l = c_l + c_(l+N) + c_(l-N) + c_(l+2 N) + c_(l-2 N) + dots.c
$

The DFT coefficients $F_k$ are sums of the true Fourier series coefficients, including arbitrarily high frequency contributions. But we cannot distinguish the high frequencies $k in (-infinity, infinity)$ from low frequencies in $k in [-N/2+1, N/2]$.

= Lecture 16: Correlation via FFT, and Gaussian Elimination as LU Factorization

== Correlation via FFT

Definitions: Correlation Vector:

$
  phi_n = 1/N sum_(l=0)^(N-1) y_(l+n) z_l quad "(1)"
$

DFT of input satisfies (by definition):

$
  y_(l+n) = sum_(m=0)^(N-1) Y_m W^(m (l+n)) quad "(2)", quad
  z_l = sum_(r=0)^(N-1) Z_r W^(r l) quad "(3)"
$

so $Z = "FFT"(z)$ and $Y = "FFT"(y)$.

DFT of correlation, $Phi = "FFT"(phi)$, satisfies

$
  Phi_k = 1/N sum_(n=0)^(N-1) phi_n W^(-n k) quad "(4)"
$

Write $Phi_k$ in terms of $Y$ and $Z$ entries.

Plug (1) into (4):

$
  Phi_k = 1/N sum_(n=0)^(N-1) W^(-n k) (1/N sum_(l=0)^(N-1) y_(l+n) z_l)
        = 1/N^2 sum_n sum_l y_(l+n) z_l W^(-n k)
$

Then plug in (2) and (3) for $y$ and $z$:

$
  Phi_k = 1/N^2 sum_n sum_l [(sum_m Y_m W^(m (l+n))) (sum_r Z_r W^(r l)) W^(-n k)]
$

Now simplify...

$
  Phi_k = 1/N^2 sum_n sum_l sum_r sum_m Y_m Z_r W^(m l) W^(m n) W^(r l) W^(-n k)
$

$
  = 1/N^2 sum_n sum_r sum_m [Y_m Z_r W^(-n (k-m)) sum_l W^(l (r+m))]
$

Apply the orthogonality identity for $r = N - m$ (braced in the notes):

$
  = 1/N^2 sum_n sum_r sum_m Y_m Z_r W^(-n (k-m)) N delta_(r, N-m)
$

Use $delta$ to eliminate another summation:

$
  = 1/N sum_n sum_m Y_m Z_(N-m) W^(-n (k-m))
$

Apply orthogonality again!

$
  = 1/N sum_m Y_m Z_(N-m) N delta_(k, m)
$

Eliminate the last sum using $delta$:

$
  Phi_k = Y_k Z_(N-k)
$

Assuming real input, $overline(Z)_k = overline(Z_(N-k))$, or $overline(Z_k) = Z_(N-k)$. Therefore

$
  Phi_k = Y_k overline(Z_k)
$

Hence the FFT of correlation can be found by multiplying pairs of entries in the FFTs of inputs $y$ and $z$.

== Gaussian Elimination as LU factorization

Solve

$
  mat(1, 1, 1; 3, 1, -3; 1, -2, -5) x = mat(1; 5; 10)
$

for $x$.

Form the augmented system and do row operations.

$
  mat(1, 1, 1, 1; 3, 1, -3, 5; 1, -2, -5, 10)
  -> R_2 := R_2 - (3) R_1, R_3 := R_3 - (1) R_1 ->
  mat(1, 1, 1, 1; 0, -2, -6, 2; 0, -3, -6, 9)
  -> R_3 := R_3 - (3/2) R_2 ->
  mat(1, 1, 1, 1; 0, -2, -6, 2; 0, 0, 3, 6)
$

System is now upper triangular. Do back substitution to recover $x$:

- $3 x_3 = 6 => x_3 = 2$
- $-2 x_2 - 6 x_3 = 2 => -2 x_2 = 14 => x_2 = -7$
- $x_1 + x_2 + x_3 = 1 => x_1 = 1 - (-7) - 2 = 6$

$
  x = mat(6; -7; 2)
$

The upper triangular matrix after row operations is the $U$ matrix in our matrix factorization $A = L U$. Where is $L$? The multiplicative factors from the row operations!

$
  L = mat(1, 0, 0; 3, 1, 0; 1, 3/2, 1), quad
  U = mat(1, 1, 1; 0, -2, -6; 0, 0, 3)
$

(Verify $A = L U$ by multiplying.)

The diagonal entries of $L$ are always all 1's. So, we only need to store the below-diagonal entries, i.e. the multiplicative factors. To save space, store them back into "$A$" itself, where we would otherwise just have zeros.

$
  mat(1, 1, 1; 3, 1, -3; 1, -2, -5)
  -> R_2 := R_2 - (3) R_1 ->
  mat(1, 1, 1; 3, -2, -6; 1, -2, -5)
  -> R_3 := R_3 - (1) R_1 ->
  mat(1, 1, 1; 3, -2, -6; 1, -3, -6)
$

$
  R_3 := R_3 - (3/2) R_2 quad
  mat(1, 1, 1; 3, -2, -6; 1, 3/2, 3)
$

In the final matrix, the boxed below-diagonal entries $3$, $1$, $3/2$ are the $L$ components, and the remaining (upper) entries are the $U$ components.

== Solving with the same matrix but different RHS

Solve $A x = b$ with $b = mat(2; -4; -7)$ without refactoring $A$.

We solve $L z = b$, then $U x = z$.

$L z = b$:

$
  mat(1, 0, 0; 3, 1, 0; 1, 3/2, 1) z = mat(2; -4; -7)
$

- $z_1 = 2$
- $3 z_1 + z_2 = -4 => -10 = z_2$
- $z_1 + 3/2 z_2 + z_3 = -7 => z_3 = 6$

so $z = mat(2; -10; 6)$.

$U x = z$:

$
  mat(1, 1, 1; 0, -2, -6; 0, 0, 3) x = mat(2; -10; 6)
$

etc., $x = mat(1; -1; 2)$.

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
