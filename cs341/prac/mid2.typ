#set document(title: "CS341 Midterm 2 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS341 Fall 2026 Midterm 2]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= Question 1 (25 points) — True/False & Multiple Choice

== (i) True or False (2 points each)

+ *False.* The shortest-length-first greedy is not optimal. Counterexample: $I_1=[1,4]$, $I_2=[4,5]$, $I_3=[5,6]$, $I_4=[4,6]$. The shortest interval is $I_2$ (length 1). Taking $I_2$ blocks $I_4$ (contained) and shares the endpoint $5$ with $I_3$ and the endpoint $4$ with $I_1$, so the greedy returns $1$ interval. The maximum is $2$: $I_1$ and $I_3$ are disjoint. Therefore shortest-first is suboptimal; the correct greedy sorts by earliest finish time.

+ *True.* Dijkstra's algorithm requires only that edge weights be nonnegative; edges of weight $0$ are allowed and correctness is unaffected.

+ *False.* Adding a constant $c>0$ to every edge weight adds exactly $(n-1)c$ to the weight of every spanning tree, so the total order of spanning-tree weights is preserved; the set of minimum spanning trees is unchanged.

+ *False.* A maximum-weight edge on a cycle can belong to some minimum spanning tree. Example: a triangle with weights $1,2,2$; the edge of weight $2$ is a maximum-weight edge on the cycle, and there is an MST containing it (together with the edge of weight $1$).

+ *False.* Top-down memoization evaluates exactly the subproblems that are reached from the initial calls, which are a subset of the subproblems filled by a correct bottom-up table; it never evaluates more distinct subproblems.

== (ii) Multiple Choice (3 points each)

+ Closed intervals $[0,3]$, $[1,4]$, $[3,5]$, $[4,6]$: at time $t=3$ the three intervals $[0,3]$, $[1,4]$, $[3,5]$ all contain $t$, so at least $3$ colours are needed; $3$ suffice since no four intervals share a point. *Answer: (C)* $3$.

+ Shortest distances: $d(s)=0$; $d(b)=1$; $d(a)=4$; $d(t)=min(4+1, 1+6)=5$ via $s -> a -> t$. *Answer: (B)* $5$.

+ Weighted interval scheduling: either skip $j$ or take $j$ and combine it with the best solution that ends before $p(j)$; *Answer: (C)* $"OPT"(j)=max("OPT"(j-1), w_j+"OPT"(p(j)))$.

+ The subset-sum DP runs in $O(n K)$ time; when $K$ is encoded in binary this is exponential in the input size, so it is pseudopolynomial. *Answer: (B)*.

+ Longest common subsequence, when $A[i] != B[j]$, drops one of the two endings: $C[i,j]=max(C[i-1,j], C[i,j-1])$. *Answer: (B)*.

= Question 2 (25 points) — A Large Part of an MST

== (i) Algorithm

```text
LargePart(G, c):
    sort E by c ascending
    F = empty set
    make-set(v) for every v in V
    for (u,v) in E (sorted order):
        if find(u) != find(v):
            union(u,v)
            F = F union {(u,v)}
            if |F| = floor(n/2):
                return F
    return F        # (unreachable if n>=2, since G is connected)
```

Since weights are distinct, the sorted order is strictly increasing in weight.

== (ii) Proof of Correctness

*Lemma 1.* $F$ is the set of the first $floor(n/2)$ edges of Kruskal's forest.

*Proof.* The algorithm accepts an edge exactly when it does not create a cycle with the already accepted edges, which is exactly Kruskal's rule, and it accepts them in increasing weight order. $square$

*Lemma 2.* $F$ is contained in some minimum spanning tree.

*Proof.* By the cut property, each accepted edge is safe: at the moment it is added, the cut between the two growing components has this edge as the unique minimum-weight edge crossing it (weights distinct). The usual exchange argument shows that every partial Kruskal forest can be extended to an MST. $square$

*Size.* $|F|=floor(n/2)>=n/2$ by the problem's requirement, satisfied with equality.

== (iii) Runtime Analysis

Sorting takes $O(m log m)$. With $m<=n^2$, $log m <= 2 log n$, so sorting is $O(m log n)$. The union-find operations take $O(m alpha(n))$. Total $O(m log n)$ time and $O(n+m)$ space.

= Question 3 (25 points) — Visiting Intervals

Input: intervals $I_i=[s_i,f_i]$ with integers $s_i<=f_i$. Output: a minimum-size set $P$ of visit times with $P inter I_i != emptyset$ for all $i$.

== (i) Algorithm

```text
VisitIntervals(I):
    sort I by f_i ascending
    P = empty set
    last = -infinity
    for [s_i, f_i] in sorted order:
        if s_i > last:
            P = P union {f_i}
            last = f_i
    return P
```

== (ii) Proof of Correctness

*Lemma (exchange).* Let $I_1$ be the interval with the smallest finish time. Then there is an optimal solution $P^*$ with $f_1 in P^*$.

*Proof.* Let $t in P^*$ be a visit in $I_1$. Replacing $t$ by $f_1$ keeps all visits valid: any interval $I_j$ hit by $t$ that does not also contain $f_1$ must satisfy $f_j < f_1$, impossible since $f_1$ is minimal; and $I_1$ is now hit at $f_1$. $square$

*Induction.* We prove that the greedy set is optimal. If no interval remains with $s_i > f_1$, then $f_1$ hits all of them (each contains $f_1$ because $s_i <= f_1 < f_i$), and one visit suffices. Otherwise let $I_k$ be the first interval in sorted order with $s_k > f_1$. Every interval $I_j$ with $j<k$ contains $f_1$, so $f_1$ is necessary, and after choosing it the problem reduces to the intervals $I_k, I_(k+1),...$. By induction on the number of intervals, the greedy is optimal on the remaining subproblem, so the total is optimal and every interval is hit.

== (iii) Runtime Analysis

Sorting takes $O(n log n)$; the scan takes $O(n)$. Total $O(n log n)$ time and $O(n)$ space.

= Question 4 (25 points) — Increasing with Alternating Parity

Input: array $A[1..n]$. Output: the maximum length $k$ of indices $i_1<...<i_k$ with strictly increasing values $A[i_1]<...<A[i_k]$ whose parities alternate.

== (i) Algorithm

$
  e[i] = "max length of a valid sequence ending at " i " with " A[i] " even",
$
$
  o[i] = "max length of a valid sequence ending at " i " with " A[i] " odd".
$

Initialize with an `if j < i and A[j] < A[i]` transition:
$
  e[i] = 1 + max({0} union {o[j] : 1 <= j < i, A[j] < A[i]}),
$
$
  o[i] = 1 + max({0} union {e[j] : 1 <= j < i, A[j] < A[i]}),
$
and use $e[i]$ only when $A[i]$ is even and $o[i]$ only when odd. Here $max(emptyset)$ is taken as $0$, so the length-$1$ sequence is covered.

```text
AltParity(A):
    ans = 0
    for i in 1..n:
        e[i] = o[i] = 1
        for j in 1..i-1:
            if A[j] < A[i]:
                if A[i] even: e[i] = max(e[i], o[j] + 1)
                else:         o[i] = max(o[i], e[j] + 1)
        ans = max(ans, e[i], o[i])
    return ans
```

For $A=(2,5,3,4,7,6)$ one optimal index sequence is $1,2,3,4,6$ with values $2,5,3,4,6$? The values $2,3,4,6$ at indices $1,3,4,6$ have parities even, odd, even, even, so they are not alternating; the correct optimal index sequence is $1,3,4,5$: values $2,3,4,7$, parities even, odd, even, odd, length $4$.

== (ii) Proof of Correctness

*Lemma.* For every $i$, $e[i]$ is the maximum length of a strictly increasing alternating subsequence ending at $i$ with an even last value, and similarly for $o[i]$ with an odd last value.

*Proof.* Induction on $i$. The subsequence ending at $i$ is either the single value (length $1$) or ends with a previous selected $j<i$ with $A[j]<A[i]$ of opposite parity; the prefix is then an optimal subsequence of the other parity ending at $j$, whose maximum length is $o[j]$ or $e[j]$ by the induction hypothesis. The recurrence maximizes over all valid predecessors, so it equals the true optimum. $square$

Taking the maximum over all $i$ and both parities covers all valid subsequences, so the output is the maximum $k$.

== (iii) Runtime Analysis

The double loop performs $O(n^2)$ transitions; the two arrays use $O(n)$ space.
