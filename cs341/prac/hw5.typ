#set document(title: "CS341 Homework 5 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Homework 5]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= 1. Facility Scheduling (10 marks)

Input: $n$ people, $m$ facilities, each person requests at most $d$ facilities, each facility is requested by at most $d$ people. Output: a schedule over at most $d$ days with each person using all requested facilities, at most one facility per person per day, at most one person per facility per day.

== Modeling

Build a bipartite multigraph $B$ with people on the left, facilities on the right, and one edge $x F$ for every request of person $x$ for facility $F$. Every vertex has degree at most $d$.

== Algorithm (Kőnig's edge-colouring theorem)

A bipartite graph with maximum degree $d$ has a proper edge-colouring with $d$ colours: the edges can be partitioned into $d$ matchings. Each colour is a day. In a matching, each person is matched to at most one facility and each facility to at most one person, so assigning each matching edge to its colour-day satisfies all constraints.

```text
FacilitySchedule(requests):
    build bipartite graph B from the request table
    Delta = max degree of B
    # colour the edges greedily in the bipartite graph
    for each edge e in any order:
        forbidden = colours already used on an edge incident to e's endpoints
        colour[e] = the smallest colour 1..Delta not in forbidden
    for day c = 1..Delta:
        for each edge e with colour c: schedule (person(e), facility(e)) on day c
    return schedule
```

The greedy edge-colouring is correct because in a bipartite graph an edge $u v$ has at most $deg(u)+deg(v)-1 <= 2d-1$ colours forbidden at its endpoints, so if we use $d+1$ colours there is always a free colour; but we want $d$ colours, so we use the constructive version of Kőnig's theorem (alternating-path recolouring) which guarantees $Delta$ colours. Since $Delta<=d$, we use at most $d$ colours, and the schedule has at most $d$ days.

== Correctness

Each colour class is a matching, so within a day no person appears twice and no facility appears twice; every request (every edge) is scheduled exactly once; the number of days equals the number of colours, which is $Delta<=d$. Hence every person uses all requested facilities within at most $d$ days.

== Complexity

Building $B$ costs $O(sum "requests")<=O(n d)$. Kőnig's constructive edge-colouring takes $O(E dot Delta) <= O(n d^2)$ time. Output size is at most $n d$. The total is polynomial, $O(n d^2)$.

= 2. Dense Subgraph (10 marks)

Input: an undirected graph $G=(V,E)$ and a positive number $r$. Output: a set $S$ with $|E(S)|/|S| >= r$, or report that no such subset exists.

== Algorithm (Charikar's peeling)

The existence of a subgraph with $|E(S)|/|S| >= r$ is equivalent to the existence of an induced subgraph with average degree at least $2r$. Peeling: repeatedly delete the vertex of minimum current degree; record the average degree of every snapshot. The maximum over all snapshots equals the maximum over all induced subgraphs of the average degree, hence decides the problem exactly.

```text
DenseSubgraph(G, r):
    S = V; deg[v] = current degree of v
    Q = priority queue of vertices by deg
    best = average degree of G
    while Q not empty and |E(S)| > 0:
        v = Q.extract_min()          # minimum current degree
        for each neighbour u of v in S:
            S = S without {v}
            deg[u] -= 1; Q.decrease_key(u, deg[u])
        best = max(best, 2|E(S)|/|S|)
    if best >= 2r: return the snapshot achieving best
    return "none"
```

Since average degree $= 2|E(S)|/|S|$, the condition $|E(S)|/|S| >= r$ is exactly average degree $>= 2r$.

== Correctness

Let $S^*$ be the optimal set with maximum density $d^* = |E(S^*)|/|S^*|$. The peeling process starts with $V$ and removes vertices one at a time; consider the first snapshot at which some vertex of $S^*$ is removed. Before that moment, all vertices of $S^*$ are still present, so the average degree of the current graph is at least the average degree of $G[S^*]$, which is $2 d^*$. Hence some recorded snapshot has density at least $d^*$; since no induced subgraph exceeds $d^*$, the maximum recorded density is exactly $d^*$. Therefore "none" is returned only when no dense set exists, and the returned snapshot is valid.

== Complexity

Each vertex is removed once and each neighbour update is a heap operation, so the running time is $O((n+m) log n)$; the space is $O(n+m)$.

= 3. Minimum Covering Set is NP-complete (10 marks)

Input: undirected $G=(V,E)$ and integer $k$. Question: is there a covering set (every vertex outside it is adjacent to a vertex inside) of size at most $k$?

== Membership in NP

A certificate is $S subset.eq V$; check $|S|<=k$ and, for every $v in V without S$, that some neighbour of $v$ lies in $S$. This is $O(n+m)$.

== NP-hardness

Reduce from Vertex Cover. Given $G=(V,E)$ and $k$, construct $G'$ by adding, for each edge $(u,v) in E$, a new vertex $w_(u v)$, and adding the edges $u w_(u v)$ and $v w_(u v)$. (No path-of-length-2 structure is needed; just attach a leaf to every edge midpoint.)

Claim: $G$ has a vertex cover of size $<=k$ iff $G'$ has a covering set of size $<=k$.

If $C$ is a vertex cover of $G$, then $C$ is also a covering set of $G'$: every new vertex $w_(u v)$ is adjacent to $u$ and to $v$, at least one of which is in $C$; every vertex $v in V$ is either in $C$ or has a neighbour in $C$, because its incident edges are covered. Hence $G'$ has a covering set of size $k$.

_($arrow.l.double$)_ Conversely, if $S$ is a covering set of $G'$ with $|S|<=k$, for each edge $(u,v)$, the vertex $w_(u v)$ is either in $S$ or has a neighbour in $S$. If $w_(u v) in S$, replace it by $u$ (size does not increase); now $u or v in S$. After these replacements, $S inter V$ is a vertex cover of $G$ with $|S inter V|<=k$.

The construction takes $O(n+m)$ time, so the problem is NP-hard; with membership in NP, it is NP-complete.

= 4. Directed Subgraph is NP-complete (10 marks)

Input: directed $G=(V,E)$, a vertex $s$, terminals $t_1,...,t_l$, and $k$. Question: is there a subgraph $H$ with at most $k$ edges containing directed paths $s -> t_i$ for all $i$?

== Membership in NP

Guessing the edge set of $H$ (at most $k$ edges) and checking reachability from $s$ to each $t_i$ in $H$ costs $O(n+m)$; so the problem is in NP.

== NP-hardness

Reduce from Vertex Cover. Given $G=(V,E)$ and $k$, build a directed graph $D$ with a source $s$, one vertex $u'$ for every $u in V$, and one terminal $t_e$ for every edge $e=(u,v)$. Add the edges $s -> u'$ for all $u$, and, for each edge $e=(u,v)$, the edges $u' -> t_e$ and $v' -> t_e$. Let the budget be $k'=|E|+k$.

If $C$ is a vertex cover with $|C|=k$, take $H$ with the edges $s -> u'$ for $u in C$ and $u' -> t_e$ for every edge $e$ incident to a cover vertex $u in C$. Then all terminals are reachable from $s$ using $k+|E|$ edges.

Conversely, if $H$ has at most $|E|+k$ edges and reaches every terminal, then each of the $|E|$ terminals needs at least one incoming edge, so at most $k$ other edges are used. The only way to enter $t_e$ is from $u'$ or $v'$; to reach $u'$ we need the edge $s -> u'$. Every terminal $t_e$ is reached, so the set $C$ of vertices $u$ with $s -> u'$ in $H$ has size at most $k$; and for every edge $e=(u,v)$, $t_e$ is reached via $u'$ or $v'$, so $u in C$ or $v in C$. Thus $C$ is a vertex cover of size at most $k$.

The construction is polynomial, and Vertex Cover is NP-complete, so Directed Subgraph is NP-hard; membership in NP follows by guessing the edge set and running a reachability search. Hence it is NP-complete.

= 5. Generalized Assignment Problem (10 marks)

Machines $i$ with capacities $C_i$ and a set of allowed jobs; job $j$ with demand $D_j$. Is there an assignment of every job to one capable machine with total demand per machine at most its capacity?

== NP-hardness

Reduce from Partition: given numbers $a_1,...,a_n$ with total $2T$, create two machines each with capacity $T$, and $n$ jobs of demand $a_i$ allowed on both machines. A valid assignment exists iff the numbers can be partitioned into two halves of equal sum. Partition is NP-complete, so GAP is NP-hard.

== Membership in NP

A certificate specifies, for each job, its machine; checking each job is allowed and each machine's load is at most its capacity takes $O(n+m)$ time.

Therefore Generalized Assignment is NP-complete.

= 6. Exam Seating Problem (10 marks)

Input: an $m times n$ grid of seats, each either broken (1) or usable (0), and a number $k$. A seating keeps at most one student per seat, no two students in seats that are left, right, upper-left, or upper-right neighbours, and no student on a broken seat. Question: can at least $k$ students be seated?

== Modeling as a maximum independent set

Build the "conflict graph" $C$: one vertex for every usable seat; two vertices are adjacent iff the corresponding seats see each other (same row with consecutive columns, or consecutive rows with the column difference exactly one, so the upper-left and upper-right neighbours).

A seating set is a set of usable seats with no two conflicting, i.e. an independent set in $C$. Hence seating at least $k$ students is exactly asking whether $C$ has an independent set of size at least $k$.

== NP-completeness

The conflict graph is the "triangular lattice king-type" graph with only the left, right, upper-left, upper-right edges. Maximum independent set on such a graph is NP-complete, which gives a reduction from MIS to the seating problem: given a graph $H$ drawn on the triangular lattice in this way, its vertices correspond to usable seats and its edges to conflicts.

More concretely, a reduction from 3-SAT places one row per variable and the standard "wire/clause" gadgets in this triangular-lattice layout; each literal is a path of seats and each clause is a gadget that can be satisfied by a student in exactly one literal position. The standard gadget construction in grids with the diagonal adjacency is polynomial.

== Membership in NP

A certificate is a set of at most $k$ seats; checking the pairwise constraints and brokenness is polynomial, so the problem is in NP.

== Conclusion

The decision version is NP-complete. (An exact maximum can then only be obtained by exponential search or by using an ILP solver in practice.)
