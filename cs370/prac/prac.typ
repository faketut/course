#set document(title: "CS370 Practice Problems — Solutions")
#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10pt)
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: false)
#set raw(theme: none)

= Floating Point

== 1. Floating-point representation

*Question.* A floating-point system is defined by a base $beta$, a mantissa length $t$, and an exponent range $[L,U]$. A nonzero number has the form
$
  x = plus.minus .b_1 b_2 dots.c b_t times beta^e,
$
with $b_1 != 0$ and $L <= e <= U$. Consider $(beta,t,L,U)=(10,6,-7,7)$, with truncation.
#strong[(a)] Let $a$ be the smallest (in absolute value) representable negative number. What is $|a-0|$?
#strong[(b)] Let $b$ be the second smallest (in absolute value) representable negative number. What is $|a-b|$?
#strong[(c)] What is the machine epsilon $E$?
#strong[(d)] If $⊕$ denotes floating-point subtraction, what floating-point number results from $2541.20 ⊕ 1.23714$?
#strong[(e)] For $x,y in F$, bound the relative error of computing $x+y$.
#strong[(f)] For real $x,y in RR$, bound the relative error of computing $x+y$. You may assume $x != -y$ and no overflow/underflow.

*Solution.*

The system is $(beta,t,L,U)=(10,6,-7,7)$ with truncation, and
$
  x = plus.minus .d_1 d_2 d_3 d_4 d_5 d_6 times 10^p,
  quad d_1 != 0, quad -7 <= p <= 7.
$

#strong[(a)] The smallest positive magnitude uses $p=-7$ and mantissa $.100000$:
$
  a = -0.100000 times 10^(-7) = -10^(-8),
  quad |a-0| = 10^(-8).
$

#strong[(b)] The next negative number is $b=-0.100001 times 10^(-7)$, so
$
  |a-b| = 0.000001 times 10^(-7) = 10^(-13).
$

#strong[(c)] For truncation,
$
  E = beta^(1-t) = 10^(-5).
$

#strong[(d)] The exact difference is $2541.20-1.23714=2539.96286$. Normalizing and truncating to six digits,
$
  op("fl")(2541.20-1.23714) = 0.253996 times 10^4 = 2539.96.
$

#strong[(e)] For $x,y in F$, the only rounding is the final addition:
$
  op("fl")(x+y)=(x+y)(1+delta), quad |delta|<=E.
$
Hence
$
  (|op("fl")(x+y)-(x+y)|)/(|x+y|) <= E.
$

#strong[(f)] For real $x,y$, first round the inputs:
$
  op("fl")(x)=x(1+delta_x), quad op("fl")(y)=y(1+delta_y),
  quad |delta_x|,|delta_y|<=E.
$
Then, ignoring $O(E^2)$,
$
  op("fl")(op("fl")(x)+op("fl")(y))
  =(x+y+x delta_x+y delta_y)(1+delta_+),
$
so
$
  "relative error" <= E(1+(|x|+|y|)/|x+y|).
$

== 2. A fictitious floating-point system

*Question.* Consider the fictitious system
$
  S={plus.minus b_1.b_2b_3 times 2^(plus.minus y): b_2,b_3,y in {0,1}, quad b_1=1 " unless " b_1=b_2=b_3=y=0}.
$
Each number is normalized unless it is zero.
#strong[(a)] Plot the elements of $S$ on the real axis.
#strong[(b)] How many elements are in $S$? What are $"OFL"$, $"UFL"$, and the machine epsilon?

*Solution.*

#strong[(a)] The positive elements are
$
  0.5, 0.625, 0.75, 0.875, quad
  1, 1.25, 1.5, 1.75, quad
  2, 2.5, 3, 3.5,
$
together with their negatives and zero. The plot is a symmetric set of points on the real line:

#image("fictitious_set.png", width: 90%)

#strong[(b)] There are $4$ mantissas and $3$ exponent choices $(0,+1,-1)$ per sign, plus zero:
$
  |S| = 2 dot 4 dot 3 + 1 = 25.
$
The largest and smallest positive values and machine epsilon are
$
  "OFL" = 3.5, quad "UFL" = 0.5, quad E = 0.25.
$
The gap from $1$ to the next float $1.25$ is $0.25$.

== 3. Storing distances

*Question.* Using $(beta,t,L,U)=(2,20,-200,200)$, store the Earth–Sun distance $1.5 times 10^8$ km and the Toronto–Waterloo distance $75$ km. What length does the last bit of the mantissa represent in each case?

*Solution.*

For $x=1.5 times 10^8$ km, $2^27 <= x < 2^28$, so the exponent is $27$. With $t=20$,
$
  "ulp" = 2^(27-(20-1)) = 2^8 = 256 "km".
$
For $x=75$ km, $2^6 <= x < 2^7$, so
$
  "ulp" = 2^(6-19) = 2^(-13) "km" approx 0.000122 "km" approx 0.122 "m".
$

= Interpolation

== 1. A cubic with two values and two derivatives at $x_1$

*Question.* #strong[(a)] Show that there is a unique cubic $p_3(x)$ satisfying
$
  p_3(x_0)=f(x_0), quad p_3(x_2)=f(x_2), quad
  p_3'(x_1)=f'(x_1), quad p_3''(x_1)=f''(x_1),
$
where $f$ is given and $x_0 != x_2$.
#strong[(b)] Derive basis functions analogous to the Lagrange basis for $p_3(x)$.

*Solution.*

#strong[(a)] Suppose two cubics $p,q$ satisfy the four conditions. Then $r=p-q$ is a cubic with
$
  r(x_0)=r(x_2)=0, quad r'(x_1)=r''(x_1)=0.
$
Since $x_0 != x_2$, write
$
  r(x)=(x-x_0)(x-x_2)(alpha x+beta).
$
Let $u=x_1-x_0$, $v=x_1-x_2$, $s=u+v$, and $Delta=u v-s^2$. At $x_1$, the conditions $r'(x_1)=r''(x_1)=0$ give
$
  alpha Delta=0.
$
Because $Delta=-(u^2+u v+v^2)!=0$ (otherwise $x_0=x_2$), $alpha=0$; then $beta=0$. Hence $r equiv 0$, so the interpolating cubic is unique.

#strong[(b)] Let
$
  u=x_1-x_0, quad v=x_1-x_2, quad s=u+v,
  quad Delta=u v-s^2.
$
A basis for the four data values is
$
  A(x) &= ((x-x_1)^3+v^3)/(v^3-u^3), \
  B(x) &= ((x-x_1)^3+u^3)/(u^3-v^3), \
  C(x) &= ((x-x_0)(x-x_2)(x-x_1-s))/Delta, \
  D(x) &= (x-x_0)(x-x_2)[1/2-(s(x-x_1-s))/(2Delta)].
$
Then
$
  A(x_0)=1, quad A(x_2)=A'(x_1)=A''(x_1)=0,
$
and similarly $B$ is the basis for $f(x_2)$; $C$ has $C'(x_1)=1$ and all other conditions zero; $D$ has $D''(x_1)=1$ and all other conditions zero. Therefore
$
  p_3(x)=f(x_0)A(x)+f(x_2)B(x)+f'(x_1)C(x)+f''(x_1)D(x).
$

== 2. Lagrange basis

*Question.* For Lagrange interpolation with $n$ data points $(x_i,y_i)$, $i=1,...,n$:
#strong[(a)] What is the degree of each $L_j (x)$?
#strong[(b)] What is $g(x)=sum_(j=1)^n L_j (x)$? Explain.

*Solution.*

#strong[(a)] Each $L_j (x)$ omits one factor from a product of $n-1$ linear factors, so its degree is $n-1$.

#strong[(b)] For every node $x_k$,
$
  sum_(j=1)^n L_j (x_k)=1.
$
The sum is a polynomial of degree at most $n-1$ that equals $1$ at $n$ distinct points, so it is identically $1$:
$
  sum_(j=1)^n L_j (x)=1.
$
This is the partition-of-unity property of the Lagrange basis.

== 3. Natural spline of $x^3$

*Question.* Let $S(x)$ be the natural spline interpolant of $x^3$ at $x=-3,-1,1,3$. What is $S(0)$?

*Solution.*

The data and nodes are odd under $x -> -x$. The natural spline is unique and the reflected spline $-S(-x)$ is also a natural spline for the same data. By uniqueness, $S(-x)=-S(x)$, so at $x=0$,
$
  S(0)=0.
$

== 4. A piecewise natural spline

*Question.* #strong[(a)] For the natural spline
$
  S(x)=cases(
    a_1+25x+9x^2+x^3 & "for " -3 <= x <= -1,
    26+a_2x+a_3x^2-x^3 & "for " -1 <= x <= 0,
    26+19x+a_4x^2+a_5x^3 & "for " 0 <= x <= 3,
    -163+208x-60x^2+a_6x^3 & "for " 3 <= x <= 4,
  )
$
determine $a_1,...,a_6$.
#strong[(b)] Compute $S(-3),S(-1),S(0),S(3)$, then construct the cubic Lagrange interpolant through these four values.

*Solution.*

#strong[(a)] Let the four pieces be $S_1,S_2,S_3,S_4$. The natural condition at the right end gives $S_4''(4)=0$, so $a_6=5$.

At $x=-1$, continuity of $S,S',S''$ gives
$
  S_1(-1)=S_2(-1) &=> a_1+a_2-a_3=44, \
  S_1'(-1)=S_2'(-1) &=> a_2-2a_3=13, \
  S_1''(-1)=S_2''(-1) &=> 2a_3+6=12.
$
Thus $a_3=3$, $a_2=19$, and $a_1=28$.

At $x=0$, continuity of $S''$ gives $2a_4=2a_3$, so $a_4=3$. At $x=3$, continuity of $S$ gives
$
  26+57+9(3)+27a_5=-163+624-540+27(5)=56,
$
so $a_5=-2$. Hence
$
  a_6=5, quad a_3=3, quad a_2=19, quad a_4=3, quad a_5=-2, quad a_1=28.
$
Thus
$
  (a_1,a_2,a_3,a_4,a_5,a_6)=(28,19,3,3,-2,5).
$

#strong[(b)] The values at the knots are
$
  S(-3)=7, quad S(-1)=11, quad S(0)=26, quad S(3)=56.
$
The cubic Lagrange interpolant through these four points is
$
  p(x)=26+397/24 x+11/18 x^2-67/72 x^3.
$

== 5. A quadratic spline

*Question.* For the quadratic spline
$
  S_i (x)=a_i (x_(i+1)-x)+b_i (x-x_i)(x-x_(i+1))+c_i (x-x_i),
  quad x in [x_i,x_(i+1)],
$
with $S_i(x_i)=f_i$, $S_i(x_(i+1))=f_(i+1)$, $S'_i(x_(i+1))=S'_(i+1)(x_(i+1))$, and given $S'(x_1)$, determine the equations for $a_i,b_i,c_i$.

*Solution.*

Let $h_i=x_(i+1)-x_i$. Evaluating at the endpoints gives
$
  a_i=f_i/h_i, quad c_i=f_(i+1)/h_i.
$
At $x_(i+1)$,
$
  S_i'(x_(i+1))=-a_i+b_i h_i+c_i,
$
while
$
  S_(i+1)'(x_(i+1))=-a_(i+1)-b_(i+1)h_(i+1)+c_(i+1).
$
Therefore, for $i=1,...,n-2$,
$
  h_i b_i+h_(i+1)b_(i+1)
  = f_i/h_i-f_(i+1)/h_i-f_(i+1)/h_(i+1)+f_(i+2)/h_(i+1).
$
The boundary condition at $x_1$ gives
$
  b_1=(f_2/h_1-f_1/h_1-S'(x_1))/h_1.
$
These $n-1$ equations determine $b_1,...,b_(n-1)$; then $a_i,c_i$ are known from the first two equations.

== 6. Natural versus clamped spline

*Question.* Is there a choice of coefficients making
$
  S(x)=cases(
    x+1 & "for " -2 <= x <= -1,
    a x^3+b x^2+c x+d & "for " -1 <= x <= 1,
    x-1 & "for " 1 <= x <= 2
  )
$
a natural cubic spline? What if it is clamped instead?

*Solution.*

Let the middle cubic be $q(x)=a x^3+b x^2+c x+d$. Continuity of $S,S',S''$ at $-1$ and $1$ gives
$
  q(-1)=q(1)=0, quad q'(-1)=q'(1)=1, quad q''(-1)=q''(1)=0.
$
The derivative conditions give $b=0$; the second-derivative conditions then give $a=0$; then $q'=c=1$. The endpoint values give $d=1$ and also require $d=-1$, a contradiction. Hence no such natural cubic spline exists.

If the spline is clamped instead, the two outer pieces already have slope $1$, so the clamped conditions add no new equations. The same contradiction remains. Therefore no clamped spline of this form exists either.

= Ordinary Differential Equations

== 1. Stability versus accuracy

*Question.* True or false: with an unconditionally stable method, one can take arbitrarily large time steps and still achieve a given accuracy.

*Solution.*

False. Unconditional stability only says the numerical solution stays bounded for every $h>0$. Accuracy still requires the local truncation error, which is a positive power of $h$, to be small. Arbitrarily large $h$ generally gives a bounded but inaccurate solution.

== 2. Verification of the first-order system

*Question.* Verify that $Y_1(x)=y(x)$, where
$
  Y_1'=Y_2, quad Y_2'=-x^2 Y_1-x Y_2,
$
and $y$ satisfies $y''+x y'+x^2 y=0$.

*Solution.*

Take $Y_1=y$ and $Y_2=y'$. Then
$
  Y_1'=Y_2, quad
  Y_2'=y''=-x y'-x^2 y=-x Y_2-x^2 Y_1,
$
using $y''+x y'+x^2 y=0$. This is exactly the given system.

== 3. Third-order equation to a first-order system

*Question.* Write
$
  y'''+sin(t)y''-g(t)y'+g(t)y=f(t)
$
as a system of three first-order equations.

*Solution.*

Set
$
  y_1=y, quad y_2=y', quad y_3=y''.
$
Then
$
  y_1' &= y_2, \
  y_2' &= y_3, \
  y_3' &= f(t)-sin(t)y_3+g(t)y_2-g(t)y_1.
$

== 4. A coupled system in first-order form

*Question.* State the following system in first-order form:
$
  u''+3v'+4u+v=t, quad v''-v'+u+v=cos(t).
$

*Solution.*

Set
$
  u_1=u, quad u_2=u', quad v_1=v, quad v_2=v'.
$
Then
$
  u_1' &= u_2, \
  v_1' &= v_2, \
  u_2' &= t-4u_1-v_1-3v_2, \
  v_2' &= cos(t)-u_1-v_1+v_2.
$

== 5. Forward and Modified Euler

*Question.* Apply Forward Euler and Modified Euler to
$
  y'=-5y, quad y(0)=5.
$
Give both schemes and the step-size restriction for stability.

*Solution.*

For $y'=-5y$:
$
  "Forward Euler:" quad y_(n+1)=(1-5h)y_n.
$
The amplification factor is $1-5h$, so stability requires
$
  |1-5h|<1 quad=> quad 0<h<2/5.
$

For Modified Euler (midpoint form),
$
  y_(n+1)=y_n+h f(t_n+h/2, y_n+h/2 f(t_n,y_n)).
$
Since $f=-5y$,
$
  y_(n+1)=(1-5h+25/2 h^2)y_n.
$
Let $z=5h$. The factor is $1-z+z^2/2$. For $z>0$, this is less than $1$, and its minimum is $1/2$ at $z=1$, so $|1-z+z^2/2|<1$ iff $0<z<2$. Thus
$
  0<h<2/5.
$

== 6. Local truncation error estimate

*Question.* A second-order method has third-order local truncation error. With $h=0.01$, one step gives $y_h=3.269472...$, while two half-steps give $y_(h/2)=3.269374...$. Estimate the local truncation error at $t_(i+1)$.

*Solution.*

Let $L_h$ be the local error of one step of size $h$, and $L_(h/2)$ that of two half-steps. For a second-order method with third-order local truncation error,
$
  L_h approx C h^3, quad L_(h/2) approx C(h/2)^3=C h^3/8.
$
Thus
$
  y_h-y_(h/2) approx L_h-L_(h/2)=7/8 C h^3=7/8 L_h,
$
so
$
  L_h approx 8/7(y_h-y_(h/2)).
$
With $y_h=3.269472$ and $y_(h/2)=3.269374$,
$
  |L_h| approx 8/7(0.000098) approx 1.12 times 10^(-4).
$
The sign depends on the sign convention for the local error; the magnitude is $1.12 times 10^(-4)$.

= Discrete Fourier Analysis

== 1. Conjugate symmetry

*Question.* Let ${f_n}$ be $N$ real samples with $N$ even.
#strong[(a)] Show $W^(-n k)+W^(-(N-n) k)=2cos(2pi n k slash N)$.
#strong[(b)] If $f_n=f_(N-n)$ for $n=1,...,N/2-1$, show that $F_k$ is real.

*Solution.*

#strong[(a)] Since $W^N=1$,
$
  W^(-(N-n) k)=W^(-N k)W^(n k)=W^(n k).
$
Therefore
$
  W^(-n k)+W^(-(N-n) k)=W^(-n k)+W^(n k)=2cos((2pi n k)/N).
$

#strong[(b)] If $f_n=f_(N-n)$, pair the $n$ and $N-n$ terms in
$
  F_k=1/N sum_(n=0)^(N-1) f_n W^(-n k).
$
For $1<=n<=N/2-1$,
$
  f_n W^(-n k)+f_(N-n)W^(-(N-n) k)
  =f_n(W^(-n k)+W^(n k))
  =2f_n cos((2pi n k)/N),
$
which is real. The endpoint terms $n=0$ and $n=N/2$ are also real. Hence $F_k$ is real.

== 2. A square-wave signal

*Question.* For the square signal
$
  f_n=cases(
    0 & "for " 0 <= n < N/4 " or " 3N/4 <= n < N,
    1 & "for " N/4 <= n < 3N/4,
  )
$
show that $F_(2k)=0$ for $k=1,...,N/2-1$.

*Solution.*

For $k=1,...,N/2-1$,
$
  F_(2 k)=1/N sum_(n=N/4)^(3 N/4-1) W^(-2 k n).
$
This is a geometric sum with ratio $r=W^(-2 k)=e^(-4pi i k/N)$:
$
  F_(2 k)=1/N r^(N/4)(1-r^(N/2))/(1-r).
$
But $r^(N/2)=e^(-2pi i k)=1$, and $r!=1$ because $2 k$ is not a multiple of $N$. Therefore $F_(2 k)=0$.

== 3. The zero-frequency coefficient

*Question.* Why is $F_0$ always the average of the input samples $f_i$?

*Solution.*

$
  F_0=1/N sum_(n=0)^(N-1) f_n W^0
  =1/N sum_(n=0)^(N-1) f_n,
$
which is the average of the data.

== 4. Adding a constant

*Question.* For a constant $c$, find the DFT of $f_0+c,...,f_(N-1)+c$ in terms of the DFT of $f_0,...,f_(N-1)$.

*Solution.*

Let $g_n=f_n+c$. Since the DFT is linear and the DFT of the constant sequence $c$ is $c$ at $k=0$ and $0$ elsewhere,
$
  G_0=F_0+c, quad G_k=F_k quad (k=1,...,N-1).
$

== 5. Direct DFT calculations

*Question.* By hand, compute the DFT of
#strong[(i)] $f=(1,2,2,1)$, $N=4$;
#strong[(ii)] $f=(1,2,3,2)$, $N=4$.
Why is the transform real in the second case?

*Solution.*

Using $F_k=1/N sum f_n W^(-n k)$:

#strong[(i)] For $f=(1,2,2,1)$, $N=4$, $W=i$:
$
  F_0=6/4=3/2,
$
$
  F_1=1/4(1-2i-2+i)=-(1+i)/4,
$
$
  F_2=1/4(1-2+2-1)=0,
$
$
  F_3=1/4(1+2i-2-i)=(-1+i)/4.
$
Thus
$
  F=(3/2, -(1+i)/4, 0, (-1+i)/4).
$

#strong[(ii)] For $f=(1,2,3,2)$:
$
  F_0=8/4=2,
$
$
  F_1=1/4(1-2i-3+2i)=-1/2,
$
$
  F_2=1/4(1-2+3-2)=0,
$
$
  F_3=1/4(1+2i-3-2i)=-1/2.
$
Thus
$
  F=(2,-1/2,0,-1/2).
$
This transform is real because $f_n=f_(N-n)$ for $n=1,2$: the sequence is even, so its DFT is real. The sequence in (i) is not even, and its transform is not real.

== 6. Parseval's theorem

*Question.* Prove Parseval's theorem:
$
  sum_(k=0)^(N-1)|F_k|^2=1/N sum_(n=0)^(N-1)|f_n|^2.
$

*Solution.*

$
  sum_(k=0)^(N-1) F_k overline(F_k)
  =1/N^2 sum_(n,m) f_n overline(f_m)
  sum_(k=0)^(N-1) W^(-n k) overline(W^(-m k)).
$
Since $overline(W^(-m k))=W^(m k)$ and the inner sum is $N$ when $n=m$ and $0$ otherwise,
$
  sum_(k=0)^(N-1)|F_k|^2
  =1/N sum_(n=0)^(N-1)|f_n|^2.
$

== 7. FFT of two real signals

*Question.* Derive an algorithm that computes the FFT of two real signals using one complex FFT.

*Solution.*

For real sequences $x_n,y_n$, form $z_n=x_n+i y_n$ and compute one complex FFT $Z_k$. Since $x,y$ are real, use conjugate symmetry:
$
  X_k=(Z_k+overline(Z_(N-k)))/2,
  quad
  Y_k=(Z_k-overline(Z_(N-k)))/(2i),
$
with indices taken modulo $N$. This costs one complex FFT plus $O(N)$ post-processing, instead of two real FFTs.

= Numerical Linear Algebra

== 1. A norm inequality

*Question.* True or false: for every $n$-vector $x$, $norm(x)_1 >= norm(x)_infinity$.

*Solution.*

True:
$
  norm(x)_1=sum_i |x_i| >= max_i |x_i|=norm(x)_infinity.
$

== 2. A zero matrix norm

*Question.* True or false: if $norm(A)=0$, then $A=0$.

*Solution.*

True. If $A!=0$, some column is nonzero, so $A x!=0$ for some $x$, and $norm(A)>=norm(A x)/norm(x)>0$. Hence $norm(A)=0$ implies $A=0$.

== 3. $U L$ decomposition

*Question.* Derive an algorithm for the $U L$ decomposition $A=U L$, assuming no pivoting is needed.

*Solution.*

Let $J$ be the reversal permutation matrix. Compute the standard LU factorization
$
  J A J = L_0 U_0,
$
where $L_0$ is unit lower triangular and $U_0$ is upper triangular. Since $J^2=I$,
$
  A=J(J A J)J=(J L_0 J)(J U_0 J).
$
The matrix $U=J L_0 J$ is unit upper triangular, and $L=J U_0 J$ is lower triangular. Therefore
$
  A=U L.
$
Applying the usual LU loops to $J A J$ and then reversing rows and columns gives the algorithm; it costs $O(n^3)$.

== 4. Solving $A^2 x=b$

*Question.* Given an LU factorization of $A$, solve $A^2 x=b$ in $O(n^2)$.

*Solution.*

Solve in two stages:
$
  A y=b, quad A x=y.
$
Each system is solved with the given LU factorization using one forward and one backward substitution. Each solve costs $O(n^2)$, so the total is $O(n^2)$.

== 5. Solving $A^T x=b$

*Question.* Given $A=L U$, solve $A^T x=b$ in $O(n^2)$.

*Solution.*

From $A=L U$,
$
  A^T=U^T L^T.
$
First solve $U^T y=b$ by forward substitution (since $U^T$ is lower triangular), then solve $L^T x=y$ by backward substitution (since $L^T$ is upper triangular). Both are $O(n^2)$.

== 6. Conditioning of the matrices

*Question.* Classify the following as well-conditioned or ill-conditioned:
$
  mat(10^10,10^(-10);10^(-10),10^10), quad
  mat(10^10,10^10;10^10,10^10), quad
  mat(10^(-10),10^(-10);10^(-10),10^(-10)).
$

*Solution.*

$
  M_1=mat(10^10,10^(-10);10^(-10),10^10), quad
  M_2=mat(10^10,10^10;10^10,10^10), quad
  M_3=mat(10^(-10),10^(-10);10^(-10),10^(-10)).
$

+ $M_1$ is well-conditioned: it is essentially $10^10 I$ with tiny off-diagonal entries, so $kappa_2(M_1) approx 1$.
+ $M_2$ and $M_3$ are singular rank-one matrices, so their condition numbers are infinite; both are ill-conditioned.

== 7. Equivalent definitions of the condition number

*Question.* Show that the two definitions of the condition number are equivalent:
$
  kappa(A)=norm(A)_2 norm(A^(-1))_2,
  quad
  kappa(A)=(max_x norm(A x)_2 slash norm(x)_2)/(min_x norm(A x)_2 slash norm(x)_2).
$

*Solution.*

For nonsingular $A$,
$
  max_(x!=0) norm(A x)_2/norm(x)_2=norm(A)_2.
$
Also,
$
  min_(x!=0) norm(A x)_2/norm(x)_2
  =1/norm(A^(-1))_2,
$
because $norm(x)=norm(A^(-1)A x)<=norm(A^(-1))norm(A x)$. Taking the ratio gives
$
  (max_x norm(A x)_2 slash norm(x)_2)/(min_x norm(A x)_2 slash norm(x)_2)
  =norm(A)_2 norm(A^(-1))_2=kappa(A).
$

== 8. LU of the tridiagonal matrix

*Question.* For the $n times n$ tridiagonal matrix with diagonal $2$ and off-diagonals $-1$, derive the recurrence for the LU factors. Show $u_i$ decreases to a limit and give a better estimate of the limit. What happens to $l_i$?

*Solution.*

For $A$ with diagonal $2$ and off-diagonals $-1$, write $A=L U$ with
$
  L=mat(1,0,0,dots.h,0; l_2,1,0,dots.h,0; 0,l_3,1,dots.h,0; dots.v,dots.v,dots.v,dots.down,dots.v; 0,0,0,l_n,1),
$
$
  U=mat(u_1,-1,0,dots.h,0; 0,u_2,-1,dots.h,0; 0,0,u_3,dots.h,0; dots.v,dots.v,dots.v,dots.down,dots.v; 0,0,0,0,u_n).
$
Matching the first column and the diagonal gives
$
  u_1=2, quad l_i=-1/u_(i-1), quad u_i=2-1/u_(i-1), quad i=2,...,n.
$
This recurrence has the closed form
$
  u_i=1+1/i, quad l_i=-(i-1)/i.
$
Thus $u_i$ decreases monotonically to $1$, with exact value $1+1/i$, while $l_i$ decreases monotonically to $-1$.

== 9. LU of a tridiagonal sparse matrix

*Question.* For the tridiagonal sparse pattern
$
  S_n=mat(
    "*","*",0,0,0;
    "*","*","*",0,0;
    0,"*","*","*",0;
    0,0,"*","*","*";
    0,0,0,"*","*"
  )_(n times n),
$
design an LU algorithm that avoids operating on zero entries, present code and the factorization, and give the operation count for factorization and solve.

*Solution.*

The matrix has the tridiagonal pattern
$
  S_n = mat(
    "*", "*", 0, 0, 0;
    "*", "*", "*", 0, 0;
    0, "*", "*", "*", 0;
    0, 0, "*", "*", "*";
    0, 0, 0, "*", "*"
  )_(n times n).
$

For a tridiagonal matrix with diagonal $d_i$, subdiagonal $a_i$ $(i=2,...,n)$, and superdiagonal $b_i$ $(i=1,...,n-1)$, the factorization has the same tridiagonal structure. Let $L$ have subdiagonal $l_i$ and $U$ have diagonal $u_i$ and superdiagonal $b_i$. Then
$
  u_1=d_1, quad
  l_i=a_i/u_(i-1), quad
  u_i=d_i-l_i b_(i-1), quad i=2,...,n.
$

```python
def tri_lu(d, a, b):
    n = len(d)
    u = d[:]
    ell = [0.0] * n
    for i in range(1, n):
        ell[i] = a[i-1] / u[i-1]
        u[i] -= ell[i] * b[i-1]
    return ell[1:], u, b
```

The factorization introduces no fill outside the three diagonals. Forward/backward substitution also touches only the three vectors. The factorization costs $O(n)$ operations, and each solve costs $O(n)$.

= Least Squares Problems

== 1. A $4 times 4$ orthogonal transformation

*Question.* Construct a $4 times 4$ orthogonal matrix $W$ such that
$
  W vec(x_1,x_2,x_3,x_4)=vec(alpha,0,0,x_4),
  quad alpha=sqrt(x_1^2+x_2^2+x_3^2).
$

*Solution.*

Let $v=(x_1,x_2,x_3)^T$ and $alpha=norm(v)_2$. If $v=0$, take $W=I$. Otherwise define the Householder vector
$
  w=v-alpha e_1, quad H=I-2(w w^T)/(w^T w).
$
Then $H$ is orthogonal and $H v=alpha e_1$. Therefore
$
  W=mat(H,0; 0^T,1)
$
is $4 times 4$ orthogonal, and
$
  W vec(x_1,x_2,x_3,x_4)=vec(alpha,0,0,x_4).
$
