// CS370 — Transcription of handwritten lecture notes (Floating Point + Interpolation)
// Sources (all in ~/workspace/course/cs370/written_notes/):
//   Notes_FP_Lecture_02.pdf (3 pp) — Machine Epsilon Example; Round-Off Error Analysis
//   Notes_Interp_Written_Lecture_03.pdf (4 pp) — Stability Analysis; Linear Interpolation/Fitting;
//       Cubic Polynomial Example; Lagrange Polynomials for 2 points
//   Notes_Interp_Lecture_04.pdf (3 pp) — Hermite Interpolation for 2 points;
//       Closed Form Hermite Interpolation; Closed Form Hermite Example
//   Notes_Interp_Lecture_05.pdf (4 pp) — Cubic Splines via Hermite;
//       Boundary Conditions for (Efficient) Cubic Splines;
//       "Efficient" Spline Example Problem; Spline Problem #2
// Total: 14 pages. Transcribed faithfully; formulas in Typst math mode.
// "[illegible: ...]" marks anything that could not be read with confidence.
#set document(title: "CS370 Written Notes — Floating Point and Interpolation (Lectures 2–5)")
#set page(paper: "us-letter", margin: (x: 0.9in, y: 0.8in))
#set text(size: 10.5pt, font: "New Computer Modern")
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none)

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
