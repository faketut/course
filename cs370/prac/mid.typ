#set document(title: "CS370 Midterm — Complete Solutions")
#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10pt)
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: false)
#set raw(theme: none)

#align(center)[
  #text(size: 18pt, weight: "bold")[CS370 Fall 2026 Midterm]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= Problem 1 (10 marks) — Floating-Point Number Systems

The system has $(beta,t,L,U)=(10,6,-7,7)$ and uses truncation. A nonzero number has the normalized form
$
  plus.minus .d_1 d_2 d_3 d_4 d_5 d_6 times 10^p,
  quad d_1 != 0, quad -7 <= p <= 7.
$

== (a) Smallest-magnitude negative number

The smallest positive magnitude is obtained by taking the smallest exponent $p=-7$ and the smallest normalized mantissa $.100000$:
$
  a = -0.100000 times 10^(-7) = -10^(-8).
$
Therefore
$
  |a-0| = 10^(-8).
$

== (b) Difference between the two smallest-magnitude negative numbers

The second smallest-magnitude negative number is
$
  b = -0.100001 times 10^(-7).
$
Hence
$
  |a-b| = |(-0.100000+0.100001) times 10^(-7)|
  = 0.000001 times 10^(-7) = 10^(-13).
$

== (c) Machine epsilon

For truncation,
$
  E = beta^(1-t) = 10^(1-6) = 10^(-5).
$

== (d) Floating-point subtraction

The exact difference is
$
  2541.20-1.23714 = 2539.96286.
$
In normalized form this is $0.253996286 times 10^4$. Truncating the mantissa to six digits gives
$
  op("fl")(2541.20-1.23714) = 0.253996 times 10^4 = 2539.96.
$

== (e) Relative error for $x,y in F$

For $x,y in F$, the only rounding is the final addition. There is a $delta$ with $|delta|<=E$ such that
$
  op("fl")(x+y) = (x+y)(1+delta).
$
Therefore
$
  (|op("fl")(x+y)-(x+y)|)/(|x+y|) = |delta| <= E.
$

== (f) Relative error for real $x,y$

Now $x,y in RR$ may not be representable. Write
$
  op("fl")(x)=x(1+delta_x), quad op("fl")(y)=y(1+delta_y),
  quad |delta_x|,|delta_y| <= E.
$
Then
$
  op("fl")(op("fl")(x)+op("fl")(y))
  = (x+y+x delta_x+y delta_y)(1+delta_+),
$
where $|delta_+|<=E$. Ignoring $O(E^2)$,
$
  (|op("fl")(op("fl")(x)+op("fl")(y))-(x+y)|)/(|x+y|)
  <= E(1+(|x|+|y|)/(|x+y|)).
$
This is the required bound; the first term comes from the addition roundoff and the second from the input representation errors.

= Problem 2 (10 marks) — Floating-Point Errors

Consider
$
  f(x) = (e^x-e^(-x))/x, quad x != 0.
$

== (a) Small $|x|$

As $x -> 0$, both $e^x$ and $e^(-x)$ approach $1$. Their difference is therefore a subtraction of two nearly equal floating-point numbers: this is *catastrophic cancellation*. The absolute error in each exponential is about $E$, while the true numerator is about $2x$. Thus the relative error in the numerator is about $E/|2x|$, which grows without bound as $x -> 0$. Dividing by $x$ does not remove the problem; it makes the relative error even larger.

Equivalently,
$
  e^x-e^(-x)=2x+O(x^3),
$
so for very small $x$ the leading term $2x$ is comparable to the roundoff error. This computation is unstable near $x=0$, even though $f(x)$ has the finite limit $2$.

== (b) A more accurate formula

Using
$
  e^x approx 1+x+x^2/2+x^3/6,
  quad
  e^(-x) approx 1-x+x^2/2-x^3/6,
$
we obtain
$
  e^x-e^(-x) approx 2x+x^3/3.
$
Therefore
$
  f(x) approx 2+x^2/3.
$
This formula is more accurate as $|x|$ becomes small for two reasons:

+ It never subtracts two numbers close to $1$, so it avoids catastrophic cancellation.
+ The omitted terms are $O(x^5)$ in the numerator, hence $O(x^4)$ in $f(x)$. Since the leading term is the constant $2$, the *relative* error is $O(x^4)$, which becomes very small as $x -> 0$.

The original formula is mathematically exact but numerically unstable; the Taylor formula is both stable and accurate for small $x$.

= Problem 3 (8 marks) — Polynomial Interpolation

The interpolation nodes are
$
  x_1=-2, quad x_2=0, quad x_3=2, quad x_4=5.
$

== (a) Lagrange basis functions $L_1$ and $L_3$

$
  L_1(x) &= ((x-0)(x-2)(x-5))/((-2-0)(-2-2)(-2-5))
  = (x(x-2)(x-5))/(-56)
  = -x(x-2)(x-5)/56, \
  L_3(x) &= ((x+2)(x-0)(x-5))/((2+2)(2-0)(2-5))
  = (x(x+2)(x-5))/(-24)
  = -x(x+2)(x-5)/24.
$

== (b) Interpolating polynomial in terms of the $f_i$

The degree-$3$ interpolating polynomial is
$
  p(x) = sum_(i=1)^4 f_i L_i (x)
  = f_1 L_1(x)+f_2 L_2(x)+f_3 L_3(x)+f_4 L_4(x),
$
where
$
  L_i (x) = product_(j != i) (x-x_j)/(x_i-x_j).
$

== (c) The polynomial for $f(x)=173x^3-92x^2+10x+231$

There is a unique polynomial of degree at most $3$ interpolating four data points with distinct $x$-coordinates (the Vandermonde matrix is nonsingular). The given function $f$ is itself a cubic polynomial and satisfies all four interpolation conditions. By uniqueness,
$
  p(x)=f(x)=173x^3-92x^2+10x+231.
$
No Lagrange expansion is needed.

= Problem 4 (14 marks) — Cubic Splines

== (a) Number of equations in the direct coefficient system

There are $n-1$ cubic pieces, hence $4(n-1)$ unknown coefficients. The conditions are:

+ $2(n-1)$ endpoint interpolation conditions (each piece passes through both endpoints);
+ $2(n-2)$ continuity conditions for $S'$ and $S''$ at the $n-2$ interior knots;
+ $2$ boundary conditions.

Thus the large linear system has
$
  2(n-1)+2(n-2)+2 = 4(n-1)
$
rows.

== (b) Determining $a,b,c$

The spline is
$
  S(x) = cases(
    a+x+9/8x^2-3/8x^3 & "for " 0 <= x <= 3,
    4+b(x-3)-9/4(x-3)^2+c(x-3)^3 & "for " 3 <= x <= 4.
  )
$
We impose all conditions.

*Interpolation.*
$
  S_1(0)=1 &=> a=1, \
  S_1(3)=4 &=> 1+3+81/8-81/8=4 quad "(automatic)", \
  S_2(4)=2 &=> 4+b-9/4+c=2.
$

*Clamped end slopes.*
$
  S_1'(0)=1 &=> 1=1 quad "(automatic)", \
  S_2'(4)=1 &=> b-9/2+3c=1.
$

*Continuity at $x=3$.*
$
  S_1(3)=S_2(3) &=> 4=4 quad "(automatic)", \
  S_1'(3)=S_2'(3) &=> 1+27/4-81/8=b &=> b=-19/8, \
  S_1''(3)=S_2''(3) &=> -9/2=-9/2 quad "(automatic)".
$
Using $b=-19/8$ in $S_2'(4)=1$:
$
  -19/8-9/2+3c=1
  quad=> quad
  -55/8+3c=1
  quad=> quad
  c=21/8.
$
Then $S_2(4)=4-19/8-9/4+21/8=2$, so the remaining interpolation condition is also satisfied. Hence
$
  a=1, quad b=-19/8, quad c=21/8.
$
All conditions are consistent; the choice exists and is unique.

== (c) Can both clamped and free conditions hold at the same end?

At an endpoint $x_1$, the clamped condition prescribes a fixed numerical value $S'(x_1)=v$, while the free (natural) condition prescribes $S''(x_1)=0$. These are not contradictory in themselves: a cubic can have a specified slope and zero second derivative at the same point. For the particular spline determined by the data, both conditions hold exactly when the prescribed clamped slope $v$ equals the slope that the natural spline has at that endpoint. Thus it is possible in that special case, but not for an arbitrary prescribed slope. The important point is that $x_1$ and $x_n$ are fixed nodes and $S'(x_1),S'(x_n)$ are fixed constants, not functions of $x$.

= Problem 5 (14 marks) — Performing Time-Stepping

== (a) Backward Euler system

The equations are
$
  y'=t+5y+3z, quad z'=1+2y-z.
$
Backward Euler with $h=1$ gives
$
  y_(n+1) &= y_n+t_(n+1)+5y_(n+1)+3z_(n+1), \
  z_(n+1) &= z_n+1+2y_(n+1)-z_(n+1).
$
Since $t_(n+1)=t_n+1$, move the unknowns to the left:
$
  -4y_(n+1)-3z_(n+1) &= y_n+t_n+1, \
  -2y_(n+1)+2z_(n+1) &= z_n+1.
$
Therefore
$
  A = mat(-4,-3; -2,2), quad
  b = vec(y_n+t_n+1, z_n+1).
$

== (b) One RK3 step

For
$
  y'=3t-2y, quad y(2)=1, quad h=2,
$
the RK3 stages are
$
  k_1 &= h f(2,1)=2(6-2)=8, \
  k_2 &= h f(3,1+k_1/2)=2(9-2 dot 5)=-2, \
  k_3 &= h f(4,1+2k_2-k_1)=2(12-2(-11))=68.
$
Thus
$
  y(4) approx y_0+1/6(k_1+4k_2+k_3)
  =1+1/6(8-8+68)
  =1+68/6
  =37/3 approx 12.3333.
$

= Problem 6 (14 marks) — Stability Analysis

The method is
$
  y_(n+1)=y_n+h(alpha f(t_n,y_n)+beta f(t_(n+1),y_(n+1))).
$

== (a) Error amplification factor

Apply the method to the test equation $y'=-lambda y$, $lambda>0$. If $epsilon_n$ is the error at step $n$, then
$
  epsilon_(n+1)
  =epsilon_n+h(alpha(-lambda)epsilon_n+beta(-lambda)epsilon_(n+1)).
$
Hence
$
  epsilon_(n+1)(1+beta h lambda)=(1-alpha h lambda)epsilon_n,
$
so
$
  epsilon_n = C^n epsilon_0,
  quad
  C=(1-alpha h lambda)/(1+beta h lambda).
$

== (b) Case $beta>0$ and $|alpha|<beta$

Let $x=h lambda>0$. Then
$
  |C| = |1-alpha x|/|1+beta x|.
$
Since $beta>0$, $1+beta x>0$. We compare squares:
$
  |1-alpha x|^2 < |1+beta x|^2
  &<=> (1-alpha x)^2 < (1+beta x)^2 \
  &<=> (alpha^2-beta^2)x^2-2(alpha+beta)x < 0 \
  &<=> (alpha+beta)x((alpha-beta)x-2) < 0.
$
Because $|alpha|<beta$, we have $alpha+beta>0$ and $alpha-beta<0$. For every $x>0$, the second factor is negative, so the product is negative. Hence $|C|<1$ for all $x>0$, and the method is *unconditionally stable*.

== (c) Case $beta>0$ and $alpha<-beta$

Again let $x=h lambda>0$ and put $gamma=-alpha>beta>0$. Then
$
  |C| = |(1+gamma x)/(1+beta x)|
  = (1+gamma x)/(1+beta x) > 1
$
for every $x>0$. Therefore the method is *unstable* for every positive step size, not merely for large $h$.

= Problem 7 (10 marks) — Truncation Error Analysis

The method is
$
  y_(n+1)=y_n+h/4[f(t_(n-1),y_(n-1))+2f(t_n,y_n)+f(t_(n+1),y_(n+1))].
$
Let $f=y'$ and expand about $t_n$. Write $y=y(t_n)$, $y'=y'(t_n)$, etc. Then
$
  y(t_(n+1)) &= y+h y'+h^2/2 y''+h^3/6 y'''+h^4/24 y''''+O(h^5), \
  y'(t_(n-1)) &= y'-h y''+h^2/2 y'''-h^3/6 y''''+O(h^4), \
  y'(t_(n+1)) &= y'+h y''+h^2/2 y'''+h^3/6 y''''+O(h^4).
$
The average in the method is
$
  h/4[y'(t_(n-1))+2y'(t_n)+y'(t_(n+1))]
  = h y' + h^3/4 y''' + O(h^5).
$
Therefore the local truncation error is
$
  "LTE" &= y(t_(n+1))-y(t_n)-h/4[y'(t_(n-1))+2y'(t_n)+y'(t_(n+1))] \
  &= 1/2 h^2 y''(t_n)-1/12 h^3 y'''(t_n)+O(h^4).
$
Thus the leading term is
$
  "LTE" = 1/2 h^2 y''(t_n)+O(h^3),
$
so
$
  alpha=2, quad beta=2, quad C=1/2.
$
