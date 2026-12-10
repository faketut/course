// CS370 — Transcription of handwritten ODE lecture notes (ODEs group).
// Sources (all in ~/workspace/course/cs370/written_notes/):
//   - Notes_ODE_Lecture_071.pdf — 6 pages (Lecture 7)
//   - Notes_ODE_Lecture_08.pdf  — 4 pages (Lecture 8)
//   - Notes_ODE_Lecture_09.pdf  — 3 pages (Lecture 9)
//   - Notes_ODE_Lecture_10.pdf  — 5 pages (Lecture 10)
//   - Notes_ODE_Lecture_11a.pdf — 2 pages (Lecture 11a)
// Total: 20 pages. Transcribed faithfully from the scanned pages; formulas
// are in real Typst math mode. One discrepancy in the notes themselves is
// flagged in place (Lecture 9, extra problem vs. its worked solution).
// Illegible items: none — every page was legible. See the transcriber note
// in Lecture 9 about the "+ t" term.

#set document(title: "CS370 — ODE Lecture Notes (Lectures 7–11a), Transcribed")
#set page(
  paper: "us-letter",
  margin: (x: 0.9in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10.5pt, font: "New Computer Modern")
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: true)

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
