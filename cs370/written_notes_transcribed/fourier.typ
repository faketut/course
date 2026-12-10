// CS370 — Transcription of handwritten Fourier / DFT / FFT lecture notes.
// Sources (all in ~/workspace/course/cs370/written_notes/):
//   Notes_Fourier_Lecture_12.pdf (4 pp)
//   Notes_Fourier_Lecture_13.pdf (4 pp)
//   Notes_Fourier_Lecture_14.pdf (5 pp)
//   Notes_Fourier_Lecture_15.pdf (5 pp)
//   Notes_Fourier_NLA_Lecture_16.pdf (5 pp)
// Total: 23 pages. Transcribed faithfully from the scanned handwriting;
// diagrams are described in words in [brackets]. Lecture 16 bridges
// Fourier into Numerical Linear Algebra (LU factorization) and is
// transcribed in full.
#set document(title: "CS370 — Fourier / DFT / FFT Lecture Notes (Lectures 12–16)")
#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.75in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10.5pt, font: "New Computer Modern")
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: true)
#show heading.where(level: 1): it => block(
  above: 12pt, below: 6pt,
  text(size: 15pt, weight: "bold", it.body),
)
#show heading.where(level: 2): it => block(
  above: 9pt, below: 3pt,
  text(size: 12pt, weight: "bold", it.body),
)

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
