#set document(title: "CS341 Homework 3 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Homework 3]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= 1. Maximum Interval Coloring (10 marks)

Input: intervals $[s_i,f_i]$ with $s_i < f_i$ (closed, so they overlap when they share an endpoint) and a colour budget $k$. We colour a maximum-size subset so that intervals with the same colour are pairwise non-overlapping.

== Algorithm

Sort all $2n$ endpoints in increasing order, with a tie broken so that an interval's *end* comes before another interval's *start* at the same coordinate (closed intervals touch, so an end must free its colour before a start can use it). Sweep the endpoints. Maintain a balanced search tree $T_c$ of free colour labels.

At a start of interval $i$: if $T_c$ is nonempty, remove any colour $c$ from $T_c$, give $i$ colour $c$, and record the pointer to its end event; otherwise reject $i$.
At an end of interval $i$ (with colour $c$): insert $c$ into $T_c$.

```text
MaxColor(I, k):
    events = [(s_i, start, i), (f_i, end, i)] for all i
    sort events: by coordinate; at equal coordinate, end before start
    free = balanced tree {1,...,k}
    for (x, type, i) in events:
        if type == start and free is not empty:
            c = free.delete_any()
            color[i] = c
        else if type == end and i was coloured:
            free.insert(color[i])
    return {(i, color[i]) : i coloured}
```

== Correctness

*Feasibility.* Two intervals with the same colour overlap iff one starts before the other ends, i.e. iff there is a point where both are active. Since at every start we use a colour that is currently free (no active interval has it), the produced colouring is proper.

*Maximality.* The set of rejected intervals is the set of starts that find no free colour; at that moment, all $k$ colours are active, so there are $k$ active intervals pairwise overlapping at that point. Any colouring of any subset with $k$ colours must have at most one interval of these $k$ per colour, so at least one of them cannot be coloured by any algorithm. The rejected interval is therefore necessary to drop; by an exchange argument, the greedy drop count equals the minimum number of uncoloured intervals.

Formally: order intervals by start. The greedy colours a maximum number because at any time the number of active intervals that have been coloured is $k$ whenever a rejection happens, and these $k$ intervals form a clique; any feasible solution must exclude at least one interval from this clique, so the number of exclusions is at least the number of greedy rejections.

== Complexity

Sorting $2n$ events is $O(n log n)$; there are $O(n)$ tree operations, each $O(log k)<=O(log n)$. Total $O(n log n)$ time and $O(n+k)$ space.

= 2. Updating Minimum Spanning Tree (10 marks)

Given $G=(V,E,w)$ and an MST $T$; the weight of one edge $e=(u,v)$ changes. We treat the two cases separately.

== (a) The weight decreases

If $e in T$: the tree $T$ remains an MST (all its edges are still in $T$, and decreasing a tree edge cannot create a better alternative).

If $e in.not T$: adding $e$ to $T$ creates exactly one cycle $C$ (the unique $u$-$v$ path in $T$ plus $e$). Find the maximum-weight edge $e'$ on the $u$-$v$ path in $T$. If $w(e) < w(e')$, replacing $e'$ by $e$ gives a lighter spanning tree of weight $w(T)-w(e')+w(e)$, which is optimal; otherwise $T$ remains an MST.

```text
DecreaseEdge(T, u, v, new):
    if edge uv in T: update weight; (find the max edge on the u-v path not needed)
    else:
        path = the u-v path in T (BFS/DFS)
        e' = maximum-weight edge on path
        if new < w(e'):
            T = T - {e'} + {(u,v)}
    return T
```

== (b) The weight increases

If $e in.not T$: $T$ stays an MST, since the weight of a non-tree edge increasing cannot create a better tree.

If $e in T$: removing $e$ splits $T$ into two components. The MST of the new graph either keeps $e$ or uses the lightest edge across the cut $delta(S)$ where $S$ is one component. Let $e^*$ be the minimum-weight edge of $E without{e}$ crossing the cut. The new MST is the lighter of keeping $e$ and swapping to $e^*$: if $w(e^*) < "new"(e)$ then replace $e$ by $e^*$, otherwise keep $T$ with the updated weight.

```text
IncreaseEdge(T, u, v, new):
    if edge uv not in T: update weight; return T
    S = component of u in T - {(u,v)}
    e* = minimum-weight edge crossing (S, V-S) excluding (u,v)
    if w(e*) < new:
        T = T - {(u,v)} + {e*}
    else:
        update weight of (u,v) to new
    return T
```

== Correctness

The cycle property governs (a): the heavy edge on the fundamental cycle can be replaced by the new light edge, and this yields an MST. The cut property governs (b): if the heaviest edge of a cut is in the tree, it must be the lightest crossing edge; after increasing $w(e)$, $e$ is the heaviest crossing edge of its cut whenever $w(e^*) < "new"(e)$, so $e$ can be removed and $e^*$ added. In both cases the resulting tree is an MST by the standard exchange argument: one swap suffices, and no series of swaps can do better because the two trees differ in one edge.

== Complexity

Path finding and maximum-edge search in (a) are $O(n)$ with BFS/DFS on the tree. In (b), the cut search over all edges is $O(m)$. Both use $O(n+m)$ space.

= 3. Sketching Data (10 marks)

Input: points $(x_i,y_i)$ with $x_1<...<x_n$, tolerance $epsilon$. Output: a partition into the minimum number $k$ of consecutive intervals and a height $h_j$ per interval with $|h_j-y_i| <= epsilon$ for all points in the interval.

== Algorithm

Greedy scanning, left to right. For a block starting at $s$, the block is valid up to $f$ iff
$
  max_(i=s..f) y_i - min_(i=s..f) y_i <= 2 epsilon,
$
because then some $h$ satisfies $|h-y_i|<=epsilon$ for all $i$ in the block (take the midpoint). From the start $s$, extend $f$ as far as possible; when adding point $f+1$ breaks the condition, close the block at $f$ with $h=(max+min)/2$, and start a new block at $f+1$.

```text
Sketch(y, eps):
    s = 1; out = []
    while s <= n:
        f = s; L = y[s]; H = y[s]
        while f+1 <= n and max(H, y[f+1]) - min(L, y[f+1]) <= 2 eps:
            f = f+1; L = min(L, y[f]); H = max(H, y[f])
        out.append((s, f, (L+H)/2))
        s = f+1
    return out
```

== Correctness

*Feasibility.* A block $[s,f]$ is valid iff its range is at most $2 epsilon$; then $"h"=(L+H)/2$ is within $epsilon$ of every point.

*Optimality (exchange).* Let $f_1$ be the last index the greedy can put in the first block. Any valid first block of any $k$-block sketch ends at some $f <= f_1$ (if it extended further, it would also be feasible for the greedy scan, contradiction). Shifting the boundary to $f_1$ only removes points from the second block, which remains valid.

Induction: greedy on the remaining suffix uses at most as many blocks as any solution, because after fixing the maximal first block, every solution uses at least one block for the points $1..f_1$, and the suffix $f_1+1..n$ is a sub-instance on which the greedy is optimal by induction.

== Complexity

The scan visits each point once for the range updates; a single pass is $O(n)$. With sorting included (already given sorted), total $O(n)$ time and $O(n)$ output space. (If one searches the maximal $f$ by binary search each time, it is $O(n log n)$ with a sparse table.)

= 4. Running to Meetings (10 marks)

Input: a complete graph with shortest-path distances $l(a,b)$, a start coffee shop $(a_0,f_0)$ and meetings $(a_i,s_i,f_i)$. The professor attends a meeting if $f_i + l(a_i,a_j) <= s_j$ for consecutive attended meetings. Maximize the number of attended meetings.

== Algorithm

Define compatibility: meeting $j$ is compatible after meeting $i$ iff $f_i+l(a_i,a_j) <= s_j$, and $j$ is reachable from the coffee shop iff $f_0+l(a_0,a_j) <= s_j$. Sort the meetings by start time (ties by finish).

This is weighted interval scheduling on a DAG: nodes are reachable meetings, with an edge $i -> j$ when $j$ is compatible after $i$. The longest path in this DAG gives the maximum number of meetings.

```text
Meetings(G, l, meetings):
    feasible = [j : f_0 + l(a_0, a_j) <= s_j]
    sort feasible by s_j
    best[i] = 1 for all feasible i
    for j in feasible (in order of s_j):
        for i before j in the sorted order:
            if feasible[i] and f_i + l(a_i, a_j) <= s_j:
                best[j] = max(best[j], best[i]+1)
    return max over feasible j of best[j]   (0 if none)
```

== Correctness

Every sequence of attended meetings is a path in the DAG (consecutive meetings satisfy the travel constraint and start times increase), and every path is a valid schedule. Hence the maximum number of meetings equals the longest path length. The DP computes the longest path ending at each meeting by induction on sorted start order: $B[j]=1+max_(i -> j)(B[i])$ over predecessors, which is exactly the recurrence of the longest path in a DAG.

== Complexity

Sorting the meetings is $O(n log n)$; evaluating all pairs $(i,j)$ is $O(n^2)$, which is $O(n^2)$ overall, with $O(n)$ space. (If the distance matrix was not precomputed, add $O(|V|^3)$ for all-pairs shortest paths.)

= 5. Facility Location (10 marks)

Input: sorted people positions $a_1<=...<=a_n$, sorted hospital candidates $p_1<=...<=p_m$, and $k$. Output: the minimum total distance when each person goes to the nearest chosen hospital.

== Algorithm

For a block of consecutive people $l..r$, let
$
  "cost"(l,r) = min_(h=1..m) sum_(q=l)^r |a_q-p_h|.
$
Because the people and the hospitals are sorted, there is an optimal solution in which the people are split into consecutive blocks and each block is served by exactly one hospital (the nearest one is monotone in the person index). Therefore:
$
  F(j,q) = "minimum total distance for the first " q " people using " j " hospitals"
$
and
$
  F(j,q) = min_(0<=l<q)(F(j-1,l)+"cost"(l+1,q)), quad F(0,0)=0, quad F(0,q)=infinity " for " q>0.
$
The answer is $F(k,n)$.

```text
FacilityLocation(a, p, k):
    for h = 1..m: for q = 1..n: pre[h][q] = sum_{t <= q} |a[t] - p[h]|
    for l = 1..n: for r = l..n:
        cost[l][r] = min over h of (pre[h][r] - pre[h][l-1])
    F[0][0] = 0; F[0][q] = INF for q >= 1
    for j = 1..k:
        for q = 1..n:
            F[j][q] = min_{0 <= l < q} (F[j-1][l] + cost[l+1][q])
    return F[k][n]
```

== Correctness

Take any $k$-subset $S$ of hospitals. Assign each person to the nearest hospital; because $a$ and $p$ are sorted, these assignments are monotone, so the people split into consecutive blocks, one per hospital. The cost of each block is at least `cost(l,r)`, so the total is at least the DP value, and `cost` is attained by some hospital, so the DP value is attained by a feasible solution. Hence $F(k,n)$ equals the optimum. The induction on $j$ (number of hospitals) and $q$ (people served) follows directly from the recurrence, which considers the last block's split point $l$.

== Complexity

Prefix sums: $O(m n)$. Block costs: $O(n^2 m)$ naively. DP: $O(k n^2)$. Memory: $O(n^2 + m n)$. Using the sorted structure (cost to a block is attained at the median's nearest hospital, computable in $O(1)$ after preprocessing), the total is $O(k n^2 + m n)$.
