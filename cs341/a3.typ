#set document(title: "CS341 Homework 3")
#set raw(theme: none)
#set text(size: 10pt)
#set par(leading: 0.62em, spacing: 0.65em)

= Problem 1 (10 points) - Maximum-Weight Independent Set in a Tree

== (i) Greedy counterexample

Take the tree with vertices $a,b,c$ and edges $a-b$, $b-c$, and weights
$
  w(a)=6, quad w(b)=10, quad w(c)=6.
$
The greedy algorithm starts with $S=emptyset$, picks the maximum positive vertex $b$, adds it to $S$, and deletes $b$ and both of its neighbors $a,c$. No positive vertex remains, so the algorithm returns
$
  S_G={b}, quad w(S_G)=10.
$
The set $S_O={a,c}$ is independent and has weight
$
  w(S_O)=6+6=12>10.
$
Thus the greedy algorithm is not optimal. (The problem is that choosing the heavy center blocks *two* moderately heavy leaves.)

== (ii) An $O(n)$-time dynamic program

Root the tree at an arbitrary vertex $r$. For every vertex $v$, let $T_v$ be the subtree rooted at $v$, and define
$
  I_0(v) &= "maximum weight of an independent set in " T_v " that excludes " v, \
  I_1(v) &= "maximum weight of an independent set in " T_v " that includes " v.
$
For a leaf, $I_0(v)=0$ and $I_1(v)=w(v)$.

For an internal vertex $v$ with children $u_1,...,u_k$:
$
  I_1(v) &= w(v) + sum_(j=1)^k I_0(u_j), \
  I_0(v) &= sum_(j=1)^k max(I_0(u_j), I_1(u_j)).
$
The first equation is forced: if $v$ is selected, none of its children can be selected. The second equation is a sum over independent choices in the disjoint child subtrees.

```text
MaxWeightIS(T, r):
    parent[r] = NIL
    order = []
    stack = [r]
    while stack is not empty:
        v = stack.pop()
        order.append(v)
        for each neighbor u of v with u != parent[v]:
            parent[u] = v
            stack.push(u)

    for v in reverse(order):
        I0[v] = 0
        I1[v] = w[v]
        for each child u of v:
            I0[v] = I0[v] + max(I0[u], I1[u])
            I1[v] = I1[v] + I0[u]

    return max(I0[r], I1[r])
```

*Correctness.* We prove by induction on the height of $T_v$ that $I_0(v)$ and $I_1(v)$ are correct.

For a leaf, the only independent set excluding $v$ is $emptyset$, of weight $0$, and the only one including $v$ is ${v}$, of weight $w(v)$.

For an internal vertex $v$, consider an independent set $S$ of $T_v$ that includes $v$. Then $S$ contains no child of $v$, and its intersection with each child subtree $T_u$ is an independent set excluding $u$; conversely, any choice of such sets, together with $v$, is independent. Hence the best weight is $w(v)+sum_u I_0(u)$, as in the first recurrence.

If $S$ excludes $v$, its intersection with each $T_u$ can be any independent set of $T_u$, and the subtrees are disjoint. Thus the best weight is $sum_u max(I_0(u),I_1(u))$, as in the second recurrence. This proves the induction.

At the root, every independent set of $T$ either includes $r$ or excludes it, so the answer is $max(I_0(r),I_1(r))$. The empty set is allowed, so if all weights are negative the returned value is $0$.

*Runtime.* The tree has $n$ vertices and $n-1$ edges. The traversal visits every vertex and scans each adjacency list once, and the bottom-up pass performs $O(1)$ work per child edge. The total time is $O(n)$, and the space is $O(n)$.

= Problem 2 (10 points) - Parity of Shortest Paths

Let $G=(V,E)$ be a DAG with real edge weights (possibly negative), and let $s$ be the source. Because $G$ is a DAG, shortest paths can be found in topological order even with negative edges.

For each vertex $v$, maintain
$
  d(v) &= "length of the shortest known " s -> v " path", \
  p(v) &= "parity of the number of shortest " s -> v " paths" quad (0="even", 1="odd").
$
Initialize $d(s)=0$, $p(s)=1$ (the empty path), and $d(v)=infinity$, $p(v)=0$ for all $v != s$.

```text
ShortestPathsParity(G, s):
    topo = TopologicalSort(G)
    for each v in V:
        d[v] = infinity
        p[v] = 0
    d[s] = 0
    p[s] = 1

    for u in topo:
        if d[u] == infinity:
            continue
        for each edge (u, v) with weight w:
            cand = d[u] + w
            if cand < d[v]:
                d[v] = cand
                p[v] = p[u]
            else if cand == d[v]:
                p[v] = p[v] XOR p[u]

    return d, p
```

*Correctness.* First, topological order guarantees that when $u$ is processed, every predecessor of $u$ has already been processed. The standard DAG shortest-path induction therefore shows that $d(v)$ is the true shortest-path length after all incoming edges of $v$ have been relaxed: every $s -> v$ path ends with some edge $(u,v)$, and its prefix is an $s -> u$ path.

For the parity, we prove that when all incoming edges of $v$ have been processed, $p(v)$ is the parity of the number of shortest $s -> v$ paths. Every shortest $s -> v$ path has a unique last edge $(u,v)$ and its prefix is a shortest $s -> u$ path. Conversely, appending $(u,v)$ to any shortest $s -> u$ path gives a shortest $s -> v$ path precisely when $d(u)+w=d(v)$. Thus the shortest paths to $v$ are partitioned by their last edge. If a strictly shorter path is found, all previously counted paths are too long and are discarded, so $p(v)$ is replaced by $p(u)$. If $d(u)+w=d(v)$, the new paths using $(u,v)$ are disjoint from those already counted, so their parities add modulo $2$, which is exactly the XOR update. The induction is completed because all predecessors of $v$ are processed before $v$.

A vertex $v$ that remains at $d(v)=infinity$ has no $s -> v$ path, and its parity remains $0$, corresponding to zero paths. The source itself has the unique empty path, so $p(s)=1$ is correct.

*Runtime.* Topological sorting takes $O(n+m)$. Each edge is relaxed exactly once, and each relaxation does $O(1)$ work. The arrays take $O(n)$ space. Hence the total time is $O(n+m)$ and the space is $O(n+m)$.

= Problem 3 (10 points) - All-Pairs Bottleneck Paths

Let
$
  B_k (u,v) = min { b(P) : P " is a " u -> v " path whose internal vertices lie in " {1,...,k} }.
$
For $k=0$, only paths with no internal vertices are allowed:
$
  B_0 (u,u)=0, quad
  B_0 (u,v) = min{w(u,v) : (u,v) in E} " for " u != v,
$
with the minimum being $infinity$ if there is no edge. (If there are parallel edges, keep the smallest one.)

For $k>=1$, a path counted by $B_k (u,v)$ either does not use vertex $k$, or it uses $k$. Because all edge weights are nonnegative, an optimal path can be taken simple: deleting a cycle cannot increase its bottleneck. Hence, if the path uses $k$, it uses $k$ exactly once, and it splits into a $u -> k$ path and a $k -> v$ path whose internal vertices lie in ${1,...,k-1}$. The bottleneck of the whole path is the maximum of the two bottlenecks. Therefore
$
  B_k (u,v) = min(B_(k-1) (u,v), max(B_(k-1) (u,k), B_(k-1) (k,v))).
$

```text
APBP(G):
    for u in V:
        for v in V:
            B[u][v] = infinity
    for u in V:
        B[u][u] = 0
    for each directed edge (u,v,w):
        B[u][v] = min(B[u][v], w)

    for k = 1 to n:
        for u = 1 to n:
            if B[u][k] == infinity:
                continue
            for v = 1 to n:
                cand = max(B[u][k], B[k][v])
                if cand < B[u][v]:
                    B[u][v] = cand

    return B
```

The update is performed in place. During the $k$-th outer iteration, the entries $B[u][k]$ and $B[k][v]$ are not changed in a way that invalidates the recurrence: any path that uses $k$ and then uses $k$ again contains a cycle, and a cycle can be removed without increasing the bottleneck. Alternatively, one may use a separate matrix for each $k$; this does not change the asymptotic bounds.

*Correctness.* We prove by induction on $k$ that $B_k (u,v)$ is the value computed after iteration $k$.

The base case $k=0$ is the initialization. For the induction step, let $P$ be an optimal $u -> v$ path with internal vertices in ${1,...,k}$. If $P$ does not contain $k$, then $P$ is counted by $B_(k-1) (u,v)$. If $P$ contains $k$, then, after removing cycles, it contains $k$ once; splitting at $k$ gives a $u -> k$ path and a $k -> v$ path with internal vertices in ${1,...,k-1}$. Their bottleneck costs are at least $B_(k-1) (u,k)$ and $B_(k-1) (k,v)$, and the bottleneck of $P$ is the maximum of the two. Thus
$
  b(P) >= max(B_(k-1) (u,k), B_(k-1) (k,v)).
$
Conversely, concatenating optimal paths for those two subproblems gives a valid path with internal vertices in ${1,...,k}$ and bottleneck exactly that maximum. Hence the minimum over all paths is the minimum of the two cases, which is the recurrence. After $k=n$, every simple path is allowed, so $B_n (u,v)=B(u,v)$.

*Runtime.* Initialization takes $O(n^2)$ time. The three nested loops perform $O(n^3)$ iterations, each with $O(1)$ work. The matrix uses $O(n^2)$ space.

= Problem 4 (10 points) - Increasing the Capacity of One Edge

Let $f$ be a maximum $s$-$t$ flow in $G$, let $C^*$ be the minimum $s$-$t$ cut capacity, and let $e={x,y}$ be the edge whose capacity is increased by $1$. Let $G'$ be the resulting graph and let $C'$ be its minimum cut capacity.

== (i) The min-cut claim

For any $s$-$t$ cut $S$, let $c(S)$ be its capacity in $G$. In $G'$, the capacity of $S$ is
$
  c'(S) = cases(c(S)+1 & "if " e " crosses " S, c(S) & "otherwise.")
$
Thus increasing $c(e)$ by $1$ increases the capacity of exactly the cuts crossed by $e$, and every cut capacity increases by at most $1$.

If *every* minimum cut of $G$ crosses $e$, then every cut that had capacity $C^*$ now has capacity $C^*+1$. Every other cut had integral capacity at least $C^*+1$, so it still has capacity at least $C^*+1$. Hence $C'=C^*+1$.

Conversely, if some minimum cut $S$ does *not* cross $e$, then $c'(S)=c(S)=C^*$, so $C'<=C^*$. Since increasing a capacity cannot decrease the minimum cut capacity, $C'=C^*$.

By the max-flow min-cut theorem, the maximum flow value equals the minimum cut capacity. Therefore the maximum-flow value increases by $1$ iff $C'=C^*+1$, which happens iff $e$ crosses every minimum cut of $G$.

== (ii) An $O(n+m)$-time update

Build the residual graph $G_f$ of the maximum flow $f$. For an undirected edge ${x,y}$ with capacity $c$, let $f_e$ be its net flow from $x$ to $y$, with $-c<=f_e<=c$. The residual capacities are
$
  r(x -> y)=c-f_e, quad r(y -> x)=c+f_e.
$
Increasing $c$ by $1$ increases both residual capacities by $1$.

Let
$
  A &= {v : v " is reachable from " s " in " G_f}, \
  B &= {v : v " can reach " t " in " G_f}.
$
Because $f$ is maximum, no $s$-$t$ path exists in $G_f$, so $A inter B=emptyset$. It is standard that every minimum cut $S$ satisfies
$
  A subset.eq S subset.eq V without B,
$
and that $A$ and $V without B$ are themselves minimum cuts. (A residual path from $s$ cannot leave $S$, and a residual path into $t$ cannot enter $S$.)

Therefore $e$ crosses every minimum cut iff exactly one endpoint of $e$ lies in $A$ and exactly one endpoint lies in $B$:

+ If exactly one endpoint lies in $A$ and exactly one lies in $B$, then every minimum cut contains the endpoint in $A$ and excludes the endpoint in $B$, so $e$ crosses every minimum cut.
+ Conversely, if $e$ crosses every minimum cut, it crosses the minimum cuts $A$ and $V without B$; hence exactly one endpoint lies in $A$ and exactly one lies in $B$.

```text
MaxFlowUpdate(G, f, s, t, e = {x,y}):
    build the residual graph G_f of f
    A, parentS = BFS(G_f, s)              # vertices reachable from s
    B, parentT = reverse-BFS(G_f, t)      # vertices that can reach t

    crossA = (x in A) XOR (y in A)
    crossB = (x in B) XOR (y in B)
    if not (crossA and crossB):
        return f                          # maximum value does not increase

    if x in A and y in B:
        # path s -> x in G_f, then the new/residual direction x -> y, then y -> t
        path = pathS(s, x) + [(x,y)] + pathT(y, t)
    else:
        # necessarily y in A and x in B
        path = pathS(s, y) + [(y,x)] + pathT(x, t)

    augment one unit of flow along path
    update the flow on every edge of path, including e
    return f
```

Here `pathS` follows the BFS tree from $s$, and `pathT` follows the reverse BFS tree from $t$.

*Correctness.* If the condition fails, part (i) says the maximum-flow value does not increase, and $f$ is still a maximum flow in $G'$ (it remains feasible because only a capacity was increased). If the condition holds, part (i) says the maximum value increases by exactly $1$. The constructed path is an augmenting path in $G'$: the prefix is a residual path from $s$, the suffix is a residual path to $t$, and the capacity increase adds one unit of residual capacity in the chosen direction of $e$. Since the two endpoints are on opposite sides of every minimum cut, one endpoint is in $A$ and the other is in $B$, so the required orientation exists. Augmenting one unit therefore produces a flow of value $|f|+1$, which is maximum because the value cannot increase by more than $1$.

*Runtime.* Building the residual graph, the two BFS traversals, the path reconstruction, and the augmentation each take $O(n+m)$ time. The extra space is $O(n+m)$.
