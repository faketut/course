#set document(title: "CS341 Homework 4")
#set raw(theme: none)
#set text(size: 10pt)
#set par(leading: 0.62em, spacing: 0.65em)

= Problem 1 (10 points) - Constructing a binary table with prescribed totals

== Algorithm

Build the following flow network.

+ Create a source $s$, a vertex $R_i$ for each row $i=1,...,m$, a vertex $C_j$ for each column $j=1,...,n$, and a sink $t$.
+ Add an edge $s -> R_i$ of capacity $r_i$ for every row $i$.
+ For every permitted position $(i,j) in A$, add an edge $R_i -> C_j$ of capacity $1$.
+ Add an edge $C_j -> t$ of capacity $c_j$ for every column $j$.

Let
$
  R = sum_(i=1)^m r_i, quad C = sum_(j=1)^n c_j.
$
If $R != C$ or $R > |A|$, return INFEASIBLE. Otherwise compute a maximum integral $s$-$t$ flow. If its value is less than $R$, return INFEASIBLE. If its value is $R$, set
$
  X_(i j) = cases(1 & "the flow on " R_i -> C_j " is 1," 0 & "otherwise.")
$
Return $X$.

```text
BinaryTable(m, n, r, c, A):
    if sum(r) != sum(c) or sum(r) > |A|:
        return INFEASIBLE
    build the network described above
    f = MaxFlow(network)              # integral capacities
    if value(f) != sum(r):
        return INFEASIBLE
    X = m x n matrix of zeros
    for each (i,j) in A:
        if flow on R_i -> C_j is 1:
            X[i][j] = 1
    return X
```

== Correctness

If a valid matrix $X$ exists, send one unit of flow on $R_i -> C_j$ for every $X_(i j)=1$. Row $i$ sends exactly $r_i$ units, column $j$ receives exactly $c_j$ units, and only permitted edges are used. This is a feasible flow of value $R$, so the maximum flow is at least $R$.

Conversely, suppose the maximum flow has value $R$. All edges out of $s$ have total capacity $R$, so every edge $s -> R_i$ is saturated; hence row $i$ sends exactly $r_i$ units. Similarly, all edges into $t$ have total capacity $R$, so every $C_j -> t$ is saturated and column $j$ receives exactly $c_j$ units. The edges $R_i -> C_j$ have capacity $1$, and the flow is integral, so each such edge carries either $0$ or $1$. Thus $X_(i j) in {0,1}$ is well defined. It is zero outside $A$, its row sums are $r_i$, and its column sums are $c_j$. Therefore a flow of value $R$ gives a valid table.

If the maximum flow is less than $R$, no valid table can exist, because any valid table would produce a flow of value $R$ as above. The checks $R!=C$ and $R>|A|$ are necessary: the first is required for the row and column totals to agree, and the second because only $|A|$ positions can receive a $1$.

== Runtime

Let $N=|A|+m+n$ be the number of vertices (and also the number of edges up to a constant factor). Each augmenting path in the Ford--Fulkerson algorithm increases the flow value by at least $1$, and the final value is at most $R<=|A|$. Each BFS/DFS search for an augmenting path takes $O(N)$ time on the residual graph. Hence the total time is
$
  O(|A| dot N) = O(N^2) = O((|A|+m+n)^2).
$

= Problem 2 (10 points) - Hitting all small sets

== Membership in NP

A certificate is a set $H subset.eq U$ with $|H|<=k$. To verify it, check $|H|<=k$, then scan every set $A_j$ and test whether $H inter A_j != emptyset$. This takes time proportional to $|U|+sum_j |A_j|$, which is polynomial in the input size. Hence the problem is in NP.

== NP-hardness

We reduce from Vertex Cover, which is NP-complete. Given an instance $G=(V,E)$ and an integer $k$ of Vertex Cover, construct an instance of Hitting Set with
$
  U = V, quad {A_e = {u,v} : e={u,v} in E}, quad "same " k.
$
Every set $A_e$ has size $2<=3$, so this is a valid instance of the restricted hitting-set problem.

A set $H subset.eq V$ hits every $A_e$ iff, for every edge $e={u,v}$, at least one of $u,v$ belongs to $H$. This is exactly the condition that $H$ is a vertex cover of $G$. Therefore
$
  G " has a vertex cover of size at most " k
  arrow.l.double
  "the constructed instance has a hitting set of size at most " k.
$
The construction takes $O(n+m)$ time. Since Vertex Cover is NP-complete, the restricted Hitting Set problem is NP-hard. Together with membership in NP, it is NP-complete.

= Problem 3 (10 points) - Deleting vertices to make a graph bipartite

== Membership in NP

A certificate is a set $S subset.eq V$ with $|S|<=k$. Delete $S$, then test whether the remaining graph is bipartite by BFS/DFS two-coloring. This takes $O(n+m)$ time, so the problem is in NP.

== NP-hardness

We reduce from Vertex Cover. Given $G=(V,E)$ and $k$, construct a graph $H$ as follows:

+ Start with all vertices and edges of $G$.
+ For every edge $e={u,v} in E$, add a new vertex $w_e$ and add the edges $u w_e$ and $v w_e$.

Thus each original edge $e={u,v}$ becomes a triangle $T_e=(u,v,w_e)$ in $H$.

*Claim.* $H$ has a vertex set $S$ of size at most $k$ such that $H[V without S]$ is bipartite iff $G$ has a vertex cover of size at most $k$.

_($arrow.l.double$)_ Suppose $C subset.eq V$ is a vertex cover of $G$ with $|C|<=k$. Delete $C$ from $H$. For every edge $e={u,v}$, at least one of $u,v$ is deleted, so the triangle $T_e$ loses a vertex. The only possible remaining edge of $T_e$ is the edge from $w_e$ to the other endpoint, and $w_e$ is incident only to $T_e$. Hence every remaining connected component is a star (or an isolated vertex), so $H[V without C]$ is a forest and therefore bipartite.

_($arrow.r.double$)_ Suppose $S$ is a vertex deletion set of size at most $k$ such that $H[V without S]$ is bipartite. For each edge $e={u,v}$, the triangle $T_e$ cannot remain intact, so $S$ contains at least one of $u,v,w_e$. If $S$ contains $w_e$ and also $u$ or $v$, simply remove $w_e$ from $S$. If it contains $w_e$ but neither $u$ nor $v$, replace $w_e$ by $u$. Neither operation increases $|S|$, and the second makes $u$ belong to the set. After doing this for every $w_e in S$, we obtain a set $S'$ of size at most $k$ that contains no $w_e$ and contains at least one endpoint of every edge $e$. Therefore $S' inter V$ is a vertex cover of $G$ of size at most $k$.

The construction takes $O(n+m)$ time. Since Vertex Cover is NP-complete, the vertex-deletion-to-bipartite problem is NP-hard. Together with membership in NP, it is NP-complete.

= Problem 4 (10 points) - A spanning tree with maximum degree three

== Membership in NP

A certificate is a set $T subset.eq E$. Verify that $T$ has exactly $n-1$ edges, is connected and acyclic on $V$ (equivalently, is a spanning tree), and that every vertex has degree at most $3$ in $T$. This takes $O(n+m)$ time, so the problem is in NP.

== NP-hardness

We reduce from Hamiltonian Path, which is NP-complete. Given a graph $G=(V,E)$ with $|V|=n$, construct $H$ by adding a new leaf $v'$ for every $v in V$, together with the edge $v v'$. Thus $H$ has $2n$ vertices and $|E|+n$ edges.

*Claim.* $H$ has a spanning tree of maximum degree at most $3$ iff $G$ has a Hamiltonian path.

_($arrow.r.double$)_ Suppose $G$ has a Hamiltonian path $P$. Let
$
  T = E(P) union {v v' : v in V}.
$
This set has $(n-1)+n=2n-1$ edges on $2n$ vertices. It is connected: $P$ connects all original vertices, and every leaf is attached to its original vertex. It is acyclic because $P$ is a path and each leaf has degree $1$. Hence $T$ is a spanning tree of $H$. Its degrees are at most $3$: an internal vertex of $P$ has its two path edges plus one leaf edge, an endpoint of $P$ has one path edge plus one leaf edge, and each $v'$ has degree $1$.

_($arrow.l.double$)_ Suppose $T$ is a spanning tree of $H$ with maximum degree at most $3$. Every leaf $v'$ has degree $1$ in $H$, so its only edge $v v'$ must belong to $T$ (otherwise $v'$ would be isolated). Therefore every original vertex $v$ already uses one of its at most three tree edges for $v v'$, leaving at most two tree edges connecting $v$ to other original vertices. Thus the edges of $T$ that lie in $G$ form a subgraph of $G$ with maximum degree at most $2$.

These $G$-edges must connect all original vertices: if two original vertices were in different components using only $G$-edges, the unique path between them in $T$ would have to pass through a leaf $v'$, but a leaf has degree $1$ and cannot be an intermediate vertex. Hence $T inter E(G)$ is a connected spanning subgraph of $G$ with maximum degree at most $2$. It is also acyclic, because it is a subgraph of the tree $T$. Therefore it is a path, so $T inter E(G)$ contains a Hamiltonian path of $G$.

The construction takes $O(n+m)$ time. Since Hamiltonian Path is NP-complete, the bounded-degree spanning-tree problem is NP-hard. Together with membership in NP, it is NP-complete.
