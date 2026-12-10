#set document(title: "CS341 Exercise 4 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Exercise 4]
  #v(2pt)
  #text(size: 12pt)[Dynamic Programming: Solutions]
]

= Good problems

== DPV 6.2 — Long trip with hotel stops

*Problem.* Hotels at mileposts $a_1<a_2<...<a_n$, start at $0$, end at $a_n$; if you travel $x$ miles in a day the penalty is $(200-x)^2$. Minimize the total penalty.

*Solution.*
$
  "OPT"(j) = "minimum penalty to reach hotel " j,
$
$
  "OPT"(0) = 0, quad
  "OPT"(j) = min_(0<=i<j)( "OPT"(i) + (200-(a_j-a_i))^2 ).
$
Here $a_0=0$ is the start. The last day before reaching $j$ starts at hotel $i$, so enumerating $i$ is complete; taking the minimum gives the optimum.

```text
RoadTrip(a):
    OPT[0] = 0
    for j = 1..n:
        OPT[j] = min over i < j of OPT[i] + (200 - (a[j]-a[i]))^2
    return OPT[n]
```

*Complexity.* $O(n^2)$ time, $O(n)$ space.

== DPV 6.4 — Word breaking

*Problem.* Decide whether $s[1..n]$ can be split into dictionary words; output such a split.

*Solution.*
$
  "valid"(j) = (s[1..j] " is a concatenation of words"),
$
$
  "valid"(0) = "true", quad
  "valid"(j) = "valid"(i-1) " for some " i " and " "dict"(s[i..j]).
$

```text
WordBreak(s, dict):
    valid[0] = true; prev[0] = -1
    for j = 1..n:
        valid[j] = false
        for i = 1..j:
            if valid[i-1] and dict(s[i..j]):
                valid[j] = true; prev[j] = i-1; break
    if not valid[n]: return "no"
    reconstruct by following prev from n
```

*Correctness.* Any split of $s[1..j]$ has a last word $s[i..j]$, and the prefix $s[1..i-1]$ must itself be splittable; the recurrence takes all such $i$, so by induction it is exact. Following `prev` gives the words.

*Complexity.* There are $O(n^2)$ substrings, each checked by a unit-time `dict` call, so $O(n^2)$ time and $O(n)$ extra space.

== DPV 6.7 — Longest palindromic subsequence

*Problem.* Return the length of the longest palindromic subsequence of $x[1..n]$.

*Solution.*
$
  L(i,j) = "length of the longest palindromic subsequence of " x[i..j],
$
$
  L(i,i) = 1, quad L(i,i-1) = 0,
$
$
  L(i,j) = cases(
    2 + L(i+1,j-1) & "if " x_i = x_j,
    max(L(i+1,j), L(i,j-1)) & "otherwise."
  )
$

*Correctness.* If $x_i=x_j$, an optimal palindrome can be taken to use both as its ends (exchange argument); otherwise the optimum omits at least one of $x_i,x_j$, so one of the two shorter intervals contains it. Induction on the interval length.

*Complexity.* $O(n^2)$ states and $O(1)$ work each: $O(n^2)$ time and space.

== DPV 6.9 — Breaking a string

*Problem.* Cut a string of length $n$ at given positions; each cut of a current piece of length $L$ costs $L$. Minimize the total cost.

*Solution.* This is the "triangulation of a polygon" DP. Sort the cut positions plus the ends $0$ and $n$; define
$
  C(i,j) = "minimum cost to make all cuts strictly between boundaries " b_i " and " b_j,
$
$
  C(i,j) = min_(i<k<j)( C(i,k) + C(k,j) + (b_j-b_i) ).
$
The first cut inside the piece $[b_i,b_j]$ is at some $k$; it costs the current piece length $b_j-b_i$ and splits the problem.

```text
StringCuts(n, cuts):
    b = [0] + sorted(cuts) + [n]
    for gap length g = 2..m+1:
        for i with j = i+g <= m+1:
            C[i][j] = min over i<k<j of C[i][k]+C[k][j]+b[j]-b[i]
    return C[0][m+1]
```

*Correctness.* Every sequence of cuts induces a binary "first cut" structure; conversely every DP choice gives a valid cutting order with exactly that cost. The minimum is taken over all first cuts.

*Complexity.* $O(m^3)$ time and $O(m^2)$ space for $m$ cuts.

= Interesting problems

== DPV 6.10 — Counting heads

*Problem.* Coins with head probabilities $p_1,...,p_n$; compute the probability of exactly $k$ heads.

*Solution.*
$
  P_i(c) = "probability of exactly " c " heads among the first " i " coins",
$
$
  P_0(0) = 1, quad
  P_i(c) = P_(i-1)(c)(1-p_i) + P_(i-1)(c-1) p_i.
$
The answer is $P_n(k)$.

*Complexity.* $O(n^2)$ time (for all $c<=k$) and $O(n)$ space with a rolling array.

== DPV 6.12 — Minimum-cost triangulation

*Problem.* Convex polygon with vertices $1..n$; triangulate (using $n-3$ non-crossing diagonals) to minimize the total diagonal length.

*Solution.*
$
  A(i,j) = "minimum cost to triangulate the polygon " i, i+1, ..., j " (sub-polygon),"
$
$
  A(i,i+1) = 0, quad
  A(i,j) = min_(i<k<j)( A(i,k) + A(k,j) + d(i,k) + d(k,j) ).
$
The edge $(i,j)$ is a diagonal of the sub-polygon (or the boundary of the original one, which has zero cost), and $k$ is the third vertex of the triangle $(i,k,j)$.

*Correctness.* Every triangulation has the triangle $(i,k,j)$ containing the edge $(i,j)$ for some $k$; the remaining parts are triangulations of the sub-polygons, so the recurrence is exact by induction on the number of vertices.

*Complexity.* $O(n^3)$ time and $O(n^2)$ space.

== DPV 6.16 — Garage sale tour

*Problem.* Visit a subset of garage sales, starting and ending at home, maximizing total value minus travel costs. Time $O(n^2 2^n)$.

*Solution (Held–Karp style).* Let $0$ be home and $d(a,b)$ the travel costs.
$
  D[S][j] = "maximum profit of a tour from home, visiting exactly the set " S " of sales, ending at " j in S,
$
$
  D[{j}][j] = v_j - d(0,j),
$
$
  D[S][j] = max_(i in S, i != j)( D[S without {j}][i] - d(i,j) ) + v_j.
$
The answer is $max_(S,j)( D[S][j] - d(j,0) )$ over nonempty $S$.

*Complexity.* $O(n^2 2^n)$ states and transitions, $O(n 2^n)$ space.

== DPV 6.25 — 3-Partition

*Problem.* Decide whether $a_1,...,a_n$ can be partitioned into three parts of equal sum. Time polynomial in $n$ and $sum a_i$.

*Solution.* If $sum a_i$ is not divisible by $3$, answer NO. Let $T=sum a_i slash 3$; a pseudo-polynomial DP with state $(s_1,s_2)$: after processing the first $i$ elements, $s_1$ and $s_2$ are the sums of groups $1$ and $2$ (the rest goes to group $3$); group sums must not exceed $T$.
$
  "reachable"[i][s_1][s_2] = "reachable"[i-1][s_1][s_2] or
  "reachable"[i-1][s_1-a_i][s_2] or
  "reachable"[i-1][s_1][s_2-a_i].
$
The answer is $"reachable"[n][T][T]$.

*Correctness.* Every partition assigns each element to one of the three groups, which is exactly a sequence of these transitions; conversely every reachable state corresponds to a partial partition.

*Complexity.* $O(n T^2)$ time and $O(T^2)$ space, which is polynomial in $n$ and $sum a_i$.

= Challenging problem

== CLRS 15-3 — Bitonic Euclidean TSP

*Problem.* Given $n$ points sorted by $x$, find a minimum-length bitonic tour (leftmost to rightmost by increasing $x$, then back by decreasing $x$).

*Solution.* Let
$
  B(i,j) = "minimum tour from the leftmost point through points " 1..max(i,j) " with one chain ending at " i " and the other at " j,
$
where $i<j$ and all points $1..j$ have been visited (in any bitonic state one endpoint is the largest index). Then
$
  B(i,j) = B(i,j-1) + d(j-1,j), quad i < j-1,
$
$
  B(j-1,j) = min_(k<j-1)( B(k,j-1) + d(k,j) ),
$
and the answer is $B(n-1,n) + d(n-1,n)$.

*Complexity.* $O(n^2)$ states and $O(1)$ / $O(n)$ work per state, so $O(n^2)$ time and $O(n^2)$ space.
