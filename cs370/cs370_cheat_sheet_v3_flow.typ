// CS370 Final — 2-page reference, v3.
// v2 (= cs370_cheat_sheet.typ) + material found ONLY in the transcribed written notes
// (course/cs370/written_notes.typ, Lectures 2-20, 70 scanned pages), marked [WN] below.
// Page 1: pre-midterm (≈1/3 of marks). Page 2: post-midterm (≈2/3) + worked recipes.
#set document(title: "CS370 Final Exam Reference")
#set page(
  paper: "us-letter",
  margin: (left: 0.22in, right: 0.22in, top: 0.14in, bottom: 0.12in),
  columns: 3,
)
#set text(size: 7.6pt, font: "New Computer Modern", fill: black)
#set par(justify: false, leading: 0.55em, spacing: 0.45em)
#set math.equation(numbering: none)
#set columns(gutter: 6pt)
#show raw.where(block: true): it => text(size: 6.2pt, it)

// native headings, styled: level 1 = chapter bar, level 2 = section
#show heading.where(level: 1): it => block(
  width: 100%, above: 5pt, below: 2pt,
  {
    text(size: 8.2pt, weight: "bold", it.body)
    line(length: 100%, stroke: 0.8pt + black)
  },
)
#show heading.where(level: 2): it => block(
  above: 3.6pt, below: 1.2pt,
  text(size: 7.6pt, weight: "bold", fill: luma(20), it.body),
)
#let rec(title, body) = block(
  width: 100%, above: 2.6pt, below: 2pt, inset: (x: 3pt, y: 1.8pt),
  stroke: 0.5pt + luma(165), radius: 1.2pt,
  {
    text(size: 6.4pt, weight: "bold", fill: luma(35))[RECIPE · #title]
    v(-2.2pt)
    line(length: 100%, stroke: 0.25pt + luma(180))
    v(0.8pt)
    body
  },
)

#align(center, block(width: 100%, below: 1pt, text(size: 9pt, weight: "bold")[CS370 Final Exam Reference]))

// ============================ PAGE 1: PRE-MIDTERM ============================
= 1. Floating Point
== System, conversion
$F(beta, t, L, U)$: numbers $plus.minus .d_1 d_2 dots.c d_t beta^e$ with $L <= e <= U$, $d_1 != 0$.
Convert $x$: (1) write in base $beta$; (2) normalise to a leading zero; (3) round-to-nearest *or* truncate to $t$ digits. Overflow: exponent too large; underflow: too small.
IEEE single $t = 24$, $L = -125$, $U = 128$, bits $1+8+23$; double $t = 53$, $L = -1021$, $U = 1024$, $1+11+52$.

== Error, epsilon, ulp
$ E_"abs" = |x_"exact" - x| quad E_"rel" = E_"abs" slash |x_"exact"| $

$s$ correct digits $arrow.l.r.double.long 0.5 dot 10^(-s) <= E_"rel" < 5 dot 10^(-s)$.
Machine epsilon = smallest $E$ with $op("fl")(1+E) > 1$: rounding $E = beta^(1-t) slash 2$, truncation $E = beta^(1-t)$.

$ op("fl")(x) = x (1+delta) quad |delta| <= E $

Floats in $[beta^(e-1), beta^e)$ are spaced $beta^(e-t)$ apart ⇒ $"ulp"(x) approx |x| beta^(1-t) approx |x| E$ (non-uniform spacing). E.g. $beta = 10$, $t = 3$: the gap is $0.01$ on $[1,10)$ but $0.1$ on $[10,100)$.

$ op("OFL") = beta^U (1 - beta^(-t)) quad op("UFL") = beta^(L-1) $
[WN] Example $F = (10, 3, -5, 5)$, round-to-nearest: $E = 1/2 beta^(1-t) = 5 dot 10^(-3)$ (halfway from 1 to next number $0.101 dot 10^1$); truncation $E = 10^(-2)$.
[WN] $(a plus.circle b) plus.circle c$: $E_"rel" <= (|a+b|)/(|a+b+c|) (E + E^2) + E$, weakened to $(|a|+|b|+|c|)/(|a+b+c|) (2E + E^2)$; covers both association orders.

== Round-off bounds
$x, y in F$: $op("fl")(x+y) = (x+y)(1+delta)$ ⇒ relative error $<= E$.
$x, y in RR$ (inputs already rounded): relative error of $x+y$ is at most $E$ times $1 + (|x|+|y|)$/$|x+y|$.
One $times$ or $slash$: $<= 2E$. $n$ operations: $<= (n-1) E$ (or $n E$/$(1 - n E)$). FP is *not associative*: add small terms first.

== Cancellation
Subtracting nearby values keeps the absolute error $approx E$ but inflates the relative error to $E$/$|x|$. Rewrite algebraically:
$e^x - e^(-x) = 2 sinh x$; $1 - cos x = 2 sin^2 (x slash 2)$;
$x^2 slash 2 - cos x = (x^2 slash 2 - 1) + (1 - cos x)$; $sqrt(x+1) - 1 = x slash (sqrt(x+1)+1)$.

== Conditioning, stability
Stable = the algorithm does not amplify round-off. Conditioning of the *problem*:

$ (Delta "out") slash ("out") = kappa dot (Delta "in") slash ("in") $

$ kappa = |x f'(x) slash f(x)| $

Total error $approx M h slash 2 + delta slash h$, minimised at $h_"opt" = sqrt(2 delta slash M)$.

#rec[Conditioning of a function][
$f(x) = sqrt(x)$: $kappa = |x f'(x) slash f(x)| = 1/2$ — always well conditioned.
$f(x) = x - 1$ near $x = 1$: $kappa = x slash |x - 1| -> infinity$ — the subtraction itself is ill conditioned, which is the cancellation above. Multiplying or dividing by $x$ near 1 is fine ($kappa approx 1$).
]

#rec[Float-system arithmetic, $(beta,t,L,U) = (10,6,-7,7)$, truncation][
Smallest positive magnitude: $.100000 times 10^(-7) = 10^(-8)$; next one $.100001 times 10^(-7)$, so the gap is $10^(-13)$. Machine epsilon $E = beta^(1-t) = 10^(-5)$. $op("OFL") = 10^7 (1 - 10^(-6)) approx 9.99999 times 10^6$, $op("UFL") = 10^(-8)$.
$2541.20 - 1.23714 = 2539.96286 = .253996286 times 10^4 arrow$ truncate ⇒ $.253996 times 10^4 = 2539.96$.
]

= 2. Interpolation
== Existence and uniqueness
$n$ distinct nodes ⇒ a unique $p$ with $deg p <= n-1$. Vandermonde $V_(i j) = x_i^(j-1)$, $det V = product_(i<j) (x_j - x_i) != 0$.

== Lagrange form
$p(x) = sum_(k=0)^n y_k L_k(x)$, with $L_k(x) = product_(j != k) (x - x_j)$/$(x_k - x_j)$; $L_k(x_j) = delta_(k j)$ and $sum_k L_k = 1$.

== Newton divided differences
$p(x) = c_0 + c_1 (x - x_0) + dots.c + c_n product_(j<n) (x - x_j)$, with $c_k = f[x_0, dots, x_k]$:

$ c_k = (f[x_(i+1), dots, x_(i+k)] - f[x_i, dots, x_(i+k-1)]) slash (x_(i+k) - x_i) $

Cheap to extend when a node is added (Lagrange needs a rebuild). It is the same unique interpolant. Cost: Vandermonde solve $O(n^3)$; Lagrange $O(n^2)$ per evaluation; Newton $O(n^2)$ to build, then Horner $O(n)$ per point.

#rec[Three points $(0,1), (1,2), (3,5)$][
$c_0 = 1$; $f[0,1] = (2-1) slash 1 = 1$; $f[1,3] = (5-2) slash 2 = 3 slash 2$; $f[0,1,3] = (3 slash 2 - 1) slash (3-0) = 1 slash 6$.
$p(x) = 1 + x + x(x-1) slash 6$. Check $p(1) = 2$, $p(3) = 4 + 1 = 5$ ✓. Degree $<= 2$ for 3 nodes.
]

#rec[Lagrange on the same three points $(0,0), (1,1), (2,0)$][
$L_1 = (x-1)(x-2) slash 2$, $L_2 = -x(x-2)$, $L_3 = x(x-1) slash 2$; weights are $y = (0,1,0)$, so
$p(x) = 0 + 1 dot (-x(x-2)) + 0 = -x^2 + 2x$, and $p(1) = 1$ ✓, $p(0) = p(2) = 0$ ✓.
]

== Interpolation error
$f(x) - p(x) = f^((n))(xi) slash n! dot product_(i=0)^n (x - x_i)$ for some $xi$ in the node span. High degree ⇒ Runge oscillation ⇒ prefer piecewise / splines.

== Piecewise linear (§2.2)
Join consecutive nodes by straight lines: on $[x_i, x_(i+1)]$,

$ p(x) = y_i + (y_(i+1) - y_i) (x - x_i) slash Delta x_i $

Continuous, interpolates every node, but $p'$ jumps at the knots (visible kinks). Error bound on each interval:

$ |f(x) - p(x)| <= h^2 slash 8 dot max |f''| quad h = max_i Delta x_i $

So refining the mesh is second order, unlike a single high-degree polynomial which can oscillate (Runge).

== Hermite cubic
Data: values $y_i$ *and* slopes $s_i$ at every node. On $[x_i, x_(i+1)]$:

$ p_i = a_i + b_i (x-x_i) + c_i (x-x_i)^2 + d_i (x-x_i)^3 $

$a_i = y_i$, $b_i = s_i$, $c_i = (3 y'_i - 2 s_i - s_(i+1))$/$Delta x_i$, $d_i = (s_(i+1) + s_i - 2 y'_i)$/$(Delta x_i)^2$, where $y'_i = (y_(i+1) - y_i)$/$Delta x_i$. Four conditions per interval ⇒ four unknowns, unique.

#rec[Fit values and derivatives: $(0,1,0)$ and $(1,2,3)$][
$Delta x = 1$, $y'_0 = 1$, so $a = 1$, $b = 0$, $c = 3(1) - 2(0) - 3 = 0$, $d = (3 + 0 - 2(1)) slash 1 = 1$.
$p(x) = 1 + x^3$: $p(0) = 1$, $p(1) = 2$, $p'(x) = 3x^2$ ⇒ $p'(0) = 0$, $p'(1) = 3$ ✓.
]

== Cubic splines
$S$ is cubic on each interval with $S, S', S''$ continuous at the knots: unknowns $4(n-1)$; conditions $2(n-1)$ interpolation $+ 2(n-2)$ continuity $= 4n - 6$, so 2 more are needed:
natural $S''(x_1) = S''(x_n) = 0$; clamped $S'(x_1), S'(x_n)$ given; periodic $S, S', S''$ agree at both ends.
The slopes satisfy, for $i = 2, dots, n-1$:

$ Delta x_i s_(i-1) + 2 (Delta x_(i-1) + Delta x_i) s_i + Delta x_(i-1) s_(i+1) = r_i $

$ r_i = 3 (Delta x_i y'_(i-1) + Delta x_(i-1) y'_i) $

natural ends: $s_1 + s_2 slash 2 = 3 y'_1 slash 2$, $s_(n-1) slash 2 + s_n = 3 y'_(n-1) slash 2$; clamped ends: rows $s_1 = s_1^*$, $s_n = s_n^*$. $T$ is diagonally dominant ⇒ Thomas algorithm, $O(n)$; then use the Hermite formulas for $a_i, b_i, c_i, d_i$.

#rec[Natural cubic spline through $(0,0), (1,1), (2,0)$][
$Delta x_i = 1$, $y'_1 = 1$, $y'_2 = -1$; natural ends give $s_1 + s_2 slash 2 = 3 slash 2$ and $s_2 slash 2 + s_3 = -3 slash 2$; the middle row is $s_1 + 4 s_2 + s_3 = 3(y'_1 + y'_2) = 0$.
Substitute the end rows: $3 s_2 = 0$ ⇒ $s_2 = 0$, $s_1 = 3 slash 2$, $s_3 = -3 slash 2$.
Interval 1: $a = 0$, $b = 3 slash 2$, $c = (3 - 3 - 0) = 0$, $d = (0 + 3 slash 2 - 2) = -1 slash 2$ ⇒ $p_1 = 3x slash 2 - x^3 slash 2$.
Interval 2: $a = 1$, $b = 0$, $c = (-3 + 3 slash 2) = -3 slash 2$, $d = (2 - 3 slash 2) = 1 slash 2$ ⇒ $p_2 = 1 - 3(x-1)^2 slash 2 + (x-1)^3 slash 2$.
Check: $p_1(1) = p_2(1) = 1$, $p_2(2) = 0$, and $p'_1(1) = p'_2(1) = 0$ ✓.
]

== Recurrence stability [WN]
$I_n = 1/n - alpha I_(n-1)$ has error $epsilon_n = (-alpha)^n epsilon_0$, so the recurrence is stable iff $|alpha| <= 1$ (errors grow geometrically otherwise); same test as ODE stability below.

= 3. Parametric Curves
== Curve, tangent, smoothness
$vec(P)(t) = (x(t), y(t))$ on $a <= t <= b$; smooth iff all derivatives exist. Tangent at $t_0$: $vec(P)(t_0) + d vec(P)(t_0) (s - t_0)$; a square (piecewise) is not smooth at its corners.

== Fitting a curve through points
(1) choose parameters $t_i$; (2) interpolate $(t_i, x_i)$ and $(t_i, y_i)$ *separately* — piecewise linear, or two cubic splines for smoothness; (3) evaluate on a fine grid $tau_j$ and plot $(x_"cs"(tau_j), y_"cs"(tau_j))$.
Arc-length parameters give uniform speed: $t_(i+1) = t_i + sqrt((x_(i+1)-x_i)^2 + (y_(i+1)-y_i)^2)$, $t_1 = 0$; using $t_i = i$ can look poor with splines.
Closed curves: repeat the first point and use periodic end conditions. Split at cusps (e.g. the digit 3) before fitting; 8–16 points per letter is enough.
#rec[Arc-length parameters for $(0,0), (1,1), (2,1)$][
$t_1 = 0$; $t_2 = 0 + sqrt(2) approx 1.414$; $t_3 = 1.414 + 1 = 2.414$ (the last segment is horizontal, length 1).
Then interpolate $(t_i, x_i) = (0,0), (1.414,1), (2.414,2)$ and $(t_i, y_i) = (0,0), (1.414,1), (2.414,1)$ separately. Using $t_i = i$ instead stretches the horizontal segment and changes the shape.
]

// variant: pagebreak removed so content flows continuously across both pages

// =========================== PAGE 2: POST-MIDTERM ===========================
= 4. Differential Equations
== One-step methods

- *FE* (explicit): $y_(n+1) = y_n + h f(t_n, y_n)$, local $O(h^2)$, 1 evaluation.
- *BE* (implicit): $y_(n+1) = y_n + h f(t_(n+1), y_(n+1))$, local $O(h^2)$, 1 solve.
- *Trapezoid*: $y_(n+1) = y_n + h/2 [f_n + f(t_(n+1), y_(n+1))]$, local $O(h^3)$.

With $f_n = f(t_n, y_n)$ and cost per step:
- *Mod. Euler*: $y^* = y_n + h f_n$, then $y_(n+1) = y_n + h slash 2 [f_n + f(t_(n+1), y^*)]$.
- *Midpoint*: $k_1 = h f_n$, $k_2 = h f(t_n + h slash 2, y_n + k_1 slash 2)$, $y_(n+1) = y_n + k_2$.
- *RK4* (local $O(h^5)$): $k_1 = h f(t_n, y_n)$, $k_2 = h f(t_n + h slash 2, y_n + k_1 slash 2)$, $k_3 = h f(t_n + h slash 2, y_n + k_2 slash 2)$, $k_4 = h f(t_n + h, y_n + k_3)$,
  $ y_(n+1) = y_n + (k_1 + 2 k_2 + 2 k_3 + k_4) slash 6 $

Local $O(h^(p+1))$ with $O(1 slash h)$ steps ⇒ global $O(h^p)$; "order" means global (FE 1, ME/trapezoid/midpoint 2, RK4 4). Cost per step: 1 evaluation (FE), 1 solve (BE), 2 (ME), 4 (RK4).

[WN] Exact leading LTE terms: trapezoid $-h^3/12 dot y'''(t_n) + O(h^4)$; BDF2 $-2 h^3/9 dot y'''(t_n) + O(h^4)$; both $O(h^3)$.
Taylor: $y(t_(n+1)) = y_n + h y'_n + h^2 slash 2 y''(xi)$ ⇒ $op("LocErr")_"FE" = h^2 slash 2 dot y''(xi) = O(h^2)$; trapezoid keeps the $h^2$ term so it is $O(h^3)$, RK4 reaches $O(h^5)$.

== Stability, step control
Test $y' = -lambda y$ ($lambda > 0$, exact solution decays); $x = lambda h$, amplification factor $C$ per step, stable iff $|C| < 1$:
- *FE*: $C = 1 - x$, stable iff $h < 2/lambda$.
- *BE*: $C = 1/(1 + x)$, stable for all $h > 0$.
- *Trapezoid*: $C = (1 - x/2)/(1 + x/2)$, stable for all $h > 0$.
- *Mod. Euler*: $C = 1 - x + x^2/2$, stable iff $x < 2$.
Error obeys $e_(n+1) = C e_n$; round-off grows as $delta/h$, so shrinking $h$ too far hurts.
Adaptive: $e = |y_"high" - y_"low"|$; if $e > "tol"$ halve $h$ and retry, else $h_"new" = 0.8 h ("tol"/e)^(1/p)$ with $p$ the *lower* order. [WN] The written notes multiply by a safety factor $alpha = 1/2$ or $3/4$ ($h_"new" = alpha h_"old" ("tol"/e)^(1/p)$); the estimate works because $e$ matches the dominant (lower-order) error term.

== Higher order and systems
$y^((m)) = g(t, y, dots, y^((m-1)))$ ⇒ $y_1' = y_2$, $y_2' = y_3$, dots, $y_m' = g(t, y_1, dots, y_m)$; then run the vector form of any method.
e.g. $y''' + sin t dot y'' - g(t) y' + g(t) y = f(t)$ ⇒ $y_1' = y_2$, $y_2' = y_3$, $y_3' = f - sin t dot y_3 + g(t) y_2 - g(t) y_1$.

```
RK4: t=t0; y=y0
while t<T:
  k1=f(t,y)
  k2=f(t+h/2, y+h*k1/2)
  k3=f(t+h/2, y+h*k2/2)
  k4=f(t+h, y+h*k3)
  y = y + h*(k1+2k2+2k3+k4)/6
  t = t + h
```

= 5. Discrete Fourier Transforms
== Euler formula [WN]
$e^(i theta) = cos theta + i sin theta$, $e^(-i theta) = cos theta - i sin theta$, $|e^(i theta)| = 1$, $overline(e^(i theta)) = e^(-i theta)$.
$ cos theta = (e^(i theta) + e^(-i theta))/2 quad sin theta = (e^(i theta) - e^(-i theta))/(2 i) $
So $W = e^(2 pi i slash N)$ lies on the unit circle, $W^N = 1$.

== Series coefficients
$f(t) = a_0 + sum_(k>=1) [a_k cos(2 pi k t slash T) + b_k sin(2 pi k t slash T)]$, with $c_k = 1 slash (2 pi) integral f(t) e^(-i k t) d t$;
$a_0 = 1 slash (2 pi) integral f$, $a_k = 1 slash pi integral f cos(k t)$, $b_k = 1 slash pi integral f sin(k t)$ over one period.

== Orthogonality identity [WN]
$ sum_(j=0)^(N-1) W^(j k) W^(-j l) = sum_(j=0)^(N-1) W^(j (k-l)) = N delta_(k l) $ for integers $k, l in [0, N-1]$: if $k = l$, $sum 1 = N$; if $k != l$, geometric series gives $sum_(j=0)^(N-1) (W^(k-l))^j = ((W^(k-l))^N - 1)/(W^(k-l) - 1) = 0$, since $(W^(k-l))^N = (W^N)^(k-l) = 1$.
$ W^(N n) = (W^N)^n = 1 $ for any integer $n$, so multiplying by $W^(N n)$ changes nothing (used to shift an exponent into $[0, N-1]$).

== Conjugate symmetry [WN]
If all $f_n$ are real, then $F_k = overline(F_(N-k))$.
Proof, using 3 facts: (1) $W^(N-k) = W^(-k)$; (2) $overline(W^j) = W^(-j)$; (3) real $x$ satisfies $x = overline(x)$.
$ overline(F_(N-k)) = overline(1/N sum_(n=0)^(N-1) f_n W^(-n (N-k))) = 1/N sum_(n=0)^(N-1) f_n overline(W^(-n (N-k))) $ by (3), since $1/N$ and $f_n$ are real; $W^(-n (N-k)) = W^(n k)$ by (1), and $overline(W^(n k)) = W^(-n k)$ by (2), so this equals $1/N sum_(n=0)^(N-1) f_n W^(-n k) = F_k$.

== DFT pair, properties
$W = e^(2 pi i slash N)$:

$ F_k = 1 slash N sum_(n=0)^(N-1) f_n W^(-n k) quad f_n = sum_(k=0)^(N-1) F_k W^(n k) $

$F_(k+N) = F_k$ (periodic); Bin $k$ is the frequency $k slash (N Delta t)$ (period $N slash k$ samples), and the highest meaningful bin is the Nyquist bin $k = N slash 2$. real $f$ ⇒ $F_k = overline(F_(N-k))$; $F_0$ = mean of $f$; Parseval $sum_k |F_k|^2 = 1 slash N sum_n |f_n|^2$.

#rec[DFT of $f = (1,2,3,4)$, so $N = 4$ and $W = e^(i pi slash 2) = i$][
$F_0 = (1+2+3+4) slash 4 = 2.5$.
$F_1 = (1 + 2 i^(-1) + 3 i^(-2) + 4 i^(-3)) slash 4 = (1 - 2i - 3 + 4i) slash 4 = -0.5 + 0.5 i$.
$F_2 = (1 - 2 + 3 - 4) slash 4 = -0.5$; by conjugate symmetry $F_3 = overline(F_1) = -0.5 - 0.5 i$.
IDFT check: $f_1 = sum_k F_k W^(k) = 2.5 + (-0.5+0.5i) i + 0.5 + (-0.5+0.5i) = 2$ ✓.
]

== FFT
Replace one size-$N$ transform by two of size $N/2$ (even and odd outputs), recursing to $N = 1$:

$ g_n = (f_n + f_(n+N slash 2)) slash 2 quad h_n = (f_n - f_(n+N slash 2)) W^(-n) slash 2 $

$ F_(2k) = "DFT"_(N slash 2)(g)_k quad F_(2k+1) = "DFT"_(N slash 2)(h)_k $

$T(N) = 2 T(N slash 2) + O(N)$ ⇒ $O(N log_2 N)$, versus $O(N^2)$ for the naive DFT. In-place output is bit-reversed (reverse the binary index).

#rec[Same $f$, $N = 4$: split, recurse, recombine][
$g = ((f_0+f_2) slash 2, (f_1+f_3) slash 2) = (2, 3)$ and $h = ((f_0-f_2) slash 2, (f_1-f_3) W^(-1) slash 2) = (-1, i)$.
$"DFT"_2(g) = (2.5, -0.5)$ gives $F_0, F_2$; $"DFT"_2(h) = (-0.5+0.5i, -0.5-0.5i)$ gives $F_1, F_3$ ✓.
]

```
FFT(f):
  N=len(f)
  if N==1: return f
  g=(f[0:N/2]+f[N/2:N])/2
  h=(f[0:N/2]-f[N/2:N])
       *W**(-n)/2
  G=FFT(g); H=FFT(h)
  out[2k]=G[k]
  out[2k+1]=H[k]; return out
```

== Aliasing, correlation, 2-D
$F_k = c_k + c_(k+N) + c_(k-N) + dots$: power above the Nyquist frequency $N slash (2T)$ folds down (fix: sample faster, or prefilter). [WN] Extended orthogonality: $F_l = c_l + c_(l+N) + c_(l-N) + dots.c$.
[WN] Butterfly example $f = [4,3,2,1,4,3,2,1]$ (3 stages + bit-reversal) gives $F = [2.5, 0, 0.5 - 0.5 i, 0, 0.5, 0, 0.5 + 0.5 i, 0]$.
Correlation $phi_n = (1 slash N) sum_i y_(i+n) z_i$ has transform $Phi_k = Y_k overline(Z_k)$; zero-pad to $2N$ to avoid wrap-around. [WN] Equivalently $Phi_k = Y_k Z_(N-k)$; for real input $Z_(N-k) = overline(Z_k)$.
2-D: $F_(k,l) = 1 slash (N M) sum_n sum_j f_(n,j) W_N^(-n k) W_M^(-j l)$ = FFT the rows, then the columns: $O(N M (log N + log M))$. Compression: drop small $|F_k|$ and invert ($F_0$ is the average).

= 6. Numerical Linear Algebra
== LU factorization
$A = L U$ with unit lower $L$; solve $L z = b$ forward ($z_i = b_i - sum_(j<i) l_(i j) z_j$), then $U x = z$ backward ($x_i = (z_i - sum_(j>i) u_(i j) x_j)$/$u_(i i)$).
Elimination: $l_(i k) = a_(i k)$/$a_(k k)$, then $a_(i j) <- a_(i j) - l_(i k) a_(k j)$. Cost $2 n^3 slash 3$ to factor, $2 n^2$ per solve. [WN] Flop detail: factor $2 n^3/3 + O(n^2)$ (from $sum k$, $sum k^2$), one triangular solve $n^2$; $L$ is the product of the inverses of the elimination matrices, and multipliers are stored in place of the eliminated entries.
$P A = L U$ with *partial pivoting*: at step $k$ swap in the largest $|a_(i k)|$ of the column (keeps $|l| <= 1$). Python `lu` gives $A = P L U$; Matlab gives $P A = L U$. Without pivoting, $mat(0,1; 1,0)$ fails at once ($a_11 = 0$), and a tiny pivot like $10^(-8)$ produces huge multipliers and catastrophic error.

#rec[LU with pivoting, 3×3][
$A = mat(0,1,2; 1,2,3; 2,1,1)$, $b = (3,6,4)$. Step 1: $|2|$ is largest in column 1 ⇒ swap rows 1 and 3 ⇒ $mat(2,1,1; 1,2,3; 0,1,2)$; $l_21 = 1 slash 2$, $l_31 = 0$; row 2 becomes $[0, 3 slash 2, 5 slash 2]$.
Step 2: pivot $3 slash 2$ ⇒ $l_32 = 1 slash (3 slash 2) = 2 slash 3$; row 3 becomes $[0, 0, 1 slash 3]$.
$L = mat(1,0,0; 1 slash 2,1,0; 0,2 slash 3,1)$, $U = mat(2,1,1; 0,3 slash 2,5 slash 2; 0,0,1 slash 3)$, and $L U = P A$ ✓. Solve $P b = (4,6,3)$: $L z = P b$ ⇒ $z = (4, 4, 1 slash 3)$; then $U x = z$ ⇒ $x = (1,1,1)$ ✓.
]

== Reuse a factorization
$A^T x = b$: $A^T = U^T L^T$ ⇒ solve $U^T y = b$, then $L^T x = y$ ($O(n^2)$). $A^2 x = b$: two solves. Inverse: $n$ solves, $O(n^3)$.

== Norms
$norm(x)_1 = sum |x_i|$, $norm(x)_2 = sqrt(sum x_i^2)$, $norm(x)_infinity = max_i |x_i|$, and $norm(x)_1 >= norm(x)_infinity$.
$norm(A) = max_(x != 0) norm(A x) slash norm(x)$; $norm(A)_1$ = max absolute *column* sum, $norm(A)_infinity$ = max absolute *row* sum, $norm(A)_2 = sqrt(lambda_max (A^T A))$.
$norm(A x) <= norm(A) norm(x)$, $norm(A B) <= norm(A) norm(B)$, $norm(I) = 1$.

== Condition number, residual
$ kappa(A) = norm(A) norm(A^(-1)) >= 1 quad kappa(alpha A) = kappa(A) $

$(norm(Delta x))$/$norm(x) <= kappa$ times $(norm(Delta b))$/$norm(b)$; and $(norm(Delta x))$/$norm(x + Delta x) <= kappa$ times $(norm(Delta A))$/$norm(A)$.
Residual $r = b - A(x + Delta x)$ gives $(norm(Delta x))$/$norm(x) <= kappa norm(r)$/$norm(b)$; rounding contributes $kappa E$. A small residual does *not* imply a small error when $kappa$ is large.

#rec[Condition number of $A = mat(1,2; 3,4)$][
$A^(-1) = mat(-2,1; 3 slash 2,-1 slash 2)$.
1-norm: $norm(A)_1 = max(4, 6) = 6$, $norm(A^(-1))_1 = max(7 slash 2, 3 slash 2) = 7 slash 2$ ⇒ $kappa_1 = 21$.
$infinity$-norm: $norm(A)_infinity = max(3, 7) = 7$, $norm(A^(-1))_infinity = max(3, 2) = 3$ ⇒ $kappa_infinity = 21$.
So a 1% relative perturbation of $b$ can move $x$ by about 21%.
]

== Thomas (tridiagonal) algorithm
$a_i x_(i-1) + b_i x_i + c_i x_(i+1) = d_i$: $c'_1 = c_1 slash b_1$, $d'_1 = d_1 slash b_1$; for $i >= 2$, with $"den" = b_i - a_i c'_(i-1)$: $c'_i = c_i slash "den"$, $d'_i = (d_i - a_i d'_(i-1))$/$"den"$; then back-substitute $x_n = d'_n$, $x_i = d'_i - c'_i x_(i+1)$. Cost $O(n)$.
For $2 x_i - x_(i-1) - x_(i+1) = b_i$: $u_1 = 2$, $u_i = 2 - 1 slash u_(i-1) = 1 + 1 slash i$.

= 7. Google PageRank
== Link and Google matrices
$P_(i j) = 1 slash "deg"(j)$ if page $j$ links to page $i$, else 0 (column $j$ = out-links of $j$); $d$ flags dead ends, $e$ = all ones. A dead-end page $j$ would give a zero column (the surfer is trapped); $e d^T slash R$ replaces that column by $1 slash R$ everywhere.

$ P' = P + (1 slash R) e d^T quad M = alpha P' + (1 - alpha)(1 slash R) e e^T $

$0 < alpha < 1$ ($alpha = 0.85$). $M$ is a *positive Markov matrix*: every $M_(i j) > 0$ and every column sums to 1.

== Markov chains, power iteration
Markov $Q$: $0 <= Q_(i j) <= 1$, $sum_i Q_(i j) = 1$; probability vector $p$: $p_i >= 0$, $sum_i p_i = 1$; $p_(n+1) = M p_n$ keeps $p$ a probability vector.

$ p_0 = e slash R quad p_k = M p_(k-1) quad "until" max_i |[p_k]_i - [p_(k-1)]_i| < "tol" $

Rank of page $i$ is $[p_infinity]_i$ where $p_infinity = lim_(k -> infinity) M^k p_0$.

#rec[$A -> B$, $A -> C$, $B -> C$, $C -> A$; $alpha = 0.85$][
Degrees $(2,1,1)$, no dead ends, $P = mat(0,0,1; 1 slash 2,0,0; 1 slash 2,1,0)$ (columns sum to 1).
$M = 0.85 P + 0.05 e e^T = mat(0.05,0.05,0.90; 0.475,0.05,0.05; 0.475,0.90,0.05)$.
$p_0 = (1 slash 3, 1 slash 3, 1 slash 3)$ ⇒ $p_1 = (0.3333, 0.1917, 0.4750)$ ⇒ $p_2 = (0.4538, 0.1917, 0.3546)$ ⇒ $p_infinity approx (0.388, 0.215, 0.397)$.
]

== Convergence
Every Markov matrix has eigenvalue 1 and all $|lambda| <= 1$; a positive Markov matrix has a unique eigenvector for $lambda = 1$, so $M^k p_0 -> c_1 x_1$ for any $p_0$ (unique once normalised). [WN] Proof idea for $|lambda| <= 1$: apply $Q^T$ to an eigenvector and look at its largest-magnitude entry; then $p_infinity = c_1 vec(x)_1$ (Theorem 7.8), unique because the $lambda = 1$ eigenspace is 1-dimensional.
Rate is set by the second eigenvalue: $|lambda_2| approx alpha$, so reaching $10^(-8)$ needs $k approx ln(10^(-8)) slash ln(0.85) approx 114$ iterations at $alpha = 0.85$.
Smaller $alpha$: faster convergence but less informative ranking ($alpha = 0$ ⇒ all pages equal). Larger $alpha$: better ranking, slower.

== Cost, general teleportation
$M p = alpha (P p + e (d^T p) slash R) + (1 - alpha) e slash R$, so with sparse $P$ each iteration is $O(R)$ — never form $M$. General teleportation $v$: $M = alpha P' + (1 - alpha) v e^T$.

```
p = ones(R)/R
repeat:
  q = alpha*(P@p + (d@p)/R)
        + (1-alpha)/R
  err = max|q-p|; p = q
until err < tol     # O(nnz(P))
```
