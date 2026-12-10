#set document(title: "CS341 Homework 4 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Homework 4]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= 1. Programming Problem: Alice and Bob in Potatoland (20 marks)

== Modeling

Time runs over the integer units $1..T$ with $T<=1000$. A farmer has energy $e in {0,1,2}$; after $k$ consecutive idle units the energy rises by $1$ (capped at $2$), and after working a shift the energy falls by $1$ (by $2$ if the shift overlaps a worked shift of the other farmer). A shift $(s,f,w,e)$ yields $w$ potatoes when worked at energy $1$ and $e$ potatoes when worked at energy $2$. Skipping a shift yields nothing.

The key observation is that the only coupling between the farmers is the "overlap with a worked shift of the other farmer" penalty, which is determined by the two shift sets, and that the energy evolution is local in time. So we process the time units in order, keeping for each farmer the current energy and the number of consecutive idle units (capped at $k$).

== Algorithm

```text
Potatoland(shiftsA, shiftsB, k, T):
    # for each farmer, map shift start -> (finish, w, e, working decision index)
    dp[(eA, iA, eB, iB)] = max potatoes, over all energies e in {0,1,2}
         and idle counters i in {0,...,k-1}
    initialise dp[(2,0,2,0)] = 0
    for t = 1..T:
        ndp = -infinity
        for state and value in dp:
            for (a in {skip, work}) for (b in {skip, work}):
                if a == work: check a shift of A starts at t and Bob's
                    currently worked shift overlaps it
                ... compute new energies and idle counters
                gain = potatoes from A's and B's worked shifts
                ndp[new state] = max(ndp[new state], value + gain)
        dp = ndp
    return max value in dp
```

Concretely, when farmer A works a shift starting at $t$: the energy drops by $1$, or by $2$ if that shift overlaps a shift of B that B worked; the idle counter resets to $0$. When A is idle at unit $t$: its counter increases, and if it reaches $k$ the energy becomes $min(2,e+1)$ and the counter resets to $0$. A may work a shift only if the resulting energy is at least $0$.

== Correctness

The DP state contains everything that affects the future: the current energies, the idle counters, and the identities of shifts in progress (the latter is determined by $t$ and the start times). At each time unit, every legal combination of decisions for both farmers is enumerated; the energy and idle updates follow the rules exactly; the reward is the sum of the yields of the worked shifts at the chosen energy. Hence every legal schedule corresponds to a DP path with the same total yield, and every DP path is a legal schedule. The maximum over the final states is the optimum.

== Complexity

States: $3 times 3 times k^2$; time units: $T$; choices: $4$. Total $O(T k^2)<=O(1000 dot 10^6)$ in the worst case, and with the idle counters capped by the rule (only the last $k$ units matter, and shifts are at most $1000$ long) it is at most a few million transitions. Space is $O(k^2)$.

= 2. Written Problem: Sketching Data with Outliers (10 marks)

Input: points $(x_i,y_i)$ with increasing $x$, tolerance $epsilon$, outlier budget $k$. Output: at most $k$ outliers and a partition into the fewest segments, each segment with a height within $epsilon$ of all its non-outliers.

== Algorithm

Step 1 (block cost). For each pair $l<=r$, let $"out"(l,r)$ be the minimum number of outliers in the block $l..r$ so that the remaining $y$-values fit in an interval of length $2 epsilon$; then heights can be chosen within $epsilon$. Compute it by a sliding window over the $y$-values sorted in increasing order: the maximum number of points that fit in a window of width $2 epsilon$ gives $"out"(l,r) = (r-l+1) - "window max"$. Doing this for all blocks costs $O(n^2 log n)$.

Step 2 (DP). Let
$
  H(i, o) = "minimum number of segments covering points " 1..i " with exactly " o " outliers".
$
Then
$
  H(i,o) = min_(0<=l<i,\ "out"(l+1,i) <= o)( H(l, o - "out"(l+1,i)) + 1 ),
$
with $H(0,0)=0$ and $H(0,o)=infinity$ for $o>0$.

```text
OutlierSketch(y, eps, k):
    for l = 1..n: for r = l..n: out[l][r] = min outliers for block l..r
    H[0][0] = 0; H[0][o] = INF for o > 0
    for i = 1..n:
        for o = 0..k:
            H[i][o] = min over l < i with out[l+1][i] <= o of
                      H[l][o - out[l+1][i]] + 1
    return min_{0 <= o <= k} H[n][o]
```

== Correctness

Any valid sketch with outliers is a partition into blocks, each of which uses at least $"out"(l,r)$ outliers; the height exists iff the non-outlier values of the block span at most $2 epsilon$. So $H(i,o)$'s recurrence enumerates all partitions of the prefix $1..i$ together with their outlier counts, and by induction on $i$ (the last block ends at $i$ and starts at $l+1$) it computes the minimum number of segments. The final minimum over $o<=k$ gives the optimum.

== Complexity

Block costs: $O(n^2 log n)$. DP: $O(k n^2)$ time and $O(k n + n^2)$ space.

= 3. Written Problem: Covering Set (10 marks)

Input: a tree $T$ with vertex weights $w_v$. A covering set $S subset.eq V$ has the property that every $v in V without S$ has a neighbour in $S$. Output: a minimum-weight covering set.

== Algorithm

Root the tree at $r$ and process vertices in postorder. For each vertex $v$, let $T_v$ be its subtree and keep three values:
The answer for the root is $min(A(r),B(r))$.

```text
CoveringSet(T, w):
    root T at r; for v in postorder:
        A[v] = w[v]; B[v] = INF; C[v] = 0     # leaf defaults
        S = 0; P = 0
        for each child u: S += min(A[u],B[u],C[u]); P += min(A[u],B[u])
        A[v] = w[v] + S
        B[v] = min over children k of ( A[k] + P - min(A[k],B[k]) )
        C[v] = P
    return min(A[r], B[r])
```

== Correctness

The three states are exhaustive for $v$: either $v in S$; or $v in.not S$ and one of its children is in $S$ (so $v$ is covered); or $v in.not S$ and no child is in $S$, so only its parent can cover it. In state $A$, children are unrestricted (each may use $C$ since $v$ covers them). In state $B$, the other children cannot rely on $v$, because their parent $v$ is not in $S$, so they must be in $A$ or $B$. In state $C$, no child may be in $S$, so every child must satisfy $A$ or $B$. Each subtree is independent, so taking the minimum per child, and the best choice of the covering child in $B$, is optimal by induction. At the root there is no parent, so $C$ is forbidden.

== Complexity

The best covering child can be found in linear time per vertex (tracking the two smallest $min(A,B)$ values), so the whole tree is processed in $O(n)$ time and $O(n)$ space.

= 4. Written Problem: Colorful Path (10 marks)

Input: a graph $G=(V,E)$ with colours $c(v) in {1,...,k}$. Output: a path of $k$ vertices with pairwise distinct colours, or report that none exists.

== Algorithm

Let $D[v][S]$ be true iff there is a simple path with all-distinct colours ending at $v$ whose colour set is exactly $S$ (with $c(v) in S$).

Base case: $D[v][S]$ is true when $S$ contains only the colour of $v$.
Recurrence: for $S$ with at least two colours and $c(v) in S$, $D[v][S]$ is true iff there is an edge $(u,v)$ with $D[u][S_0]$ true, where $S_0$ is $S$ with the colour of $v$ removed.

```text
ColorfulPath(G, c):
    D[v][S] = false for all v, S
    for v: D[v][set(c(v))] = true
    for size = 2..k:
        for S with |S| = size:
            for edge (u,v) with c(v) in S:
                if D[u][S without set(c(v))]: D[v][S] = true
    return any v with D[v][{1..k}] = true
```

== Correctness

*Soundness.* Induction on $|S|$: if $D[u][S S_0]$ holds, there is a path ending at $u$ with exactly those colours; appending $v$ (whose colour is not in that set) keeps all colours distinct and creates the colour set $S$.

*Completeness.* A colour-distinct path ending at $v$ with colour set $S$ has a predecessor $u$ on the path, and the prefix ends at $u$ with the colour set $S$ minus the colour of $v$, so the recurrence detects it. The DP processes sets by increasing size and only uses strictly smaller sets.

The answer for the full colour set is a path with k distinct colours, hence exactly k vertices.

== Complexity

There are many states, one for every vertex and every colour subset. For each subset, checking all edges costs time proportional to the number of edges, so the running time is within the required bound, and the space is also within the required bound.
