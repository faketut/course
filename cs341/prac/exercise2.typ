#set document(title: "CS341 Exercise 2 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Exercise 2]
  #v(2pt)
  #text(size: 12pt)[Graphs: Solutions]
]

= Good problems

== DPV 3.5 — Reversing a directed graph

*Problem.* Given a directed graph $G=(V,E)$ in adjacency-list form, compute $G^R=(V,E^R)$ with $E^R={(v,u) : (u,v) in E}$ in linear time.

*Solution.* Create an empty list $upright("Adj")^R[v]$ for every $v in V$. Scan every adjacency list $upright("Adj")[u]$; for each edge $(u,v)$, append $u$ to $upright("Adj")^R[v]$. Every edge is processed exactly once, and each append is $O(1)$ (use a dynamic array or a preallocated array of size $m$ with counting sort of targets), so the total is $O(n+m)$ time and space.

```text
Reverse(G):
    for v in V: upright("Adj")^R[v] = empty list
    for u in V:
        for v in upright("Adj")[u]:
            upright("Adj")^R[v].append(u)
    return upright("Adj")^R
```

== DPV 3.9 — Computing `twodegree`

*Problem.* For each vertex $u$, `twodegree[u]` is the sum of the degrees of its neighbours. Compute all values in $O(n+m)$.

*Solution.* Initialize `twodegree[u] = 0` for all $u$. First compute `deg[v]` by scanning the adjacency lists (one pass). Then, for every $u$, iterate over its neighbours and add `deg[v]`; no sorting or repeated scans are needed:
$
  "twodegree"[u] = sum_(v in upright("Adj")[u]) "deg"[v].
$
Each adjacency entry contributes once, so the time is $O(n+m)$ and the space $O(n)$.

```text
TwoDegree(G):
    deg[v] = |upright("Adj")[v]| for all v
    twodegree[u] = 0 for all u
    for u in V: for v in upright("Adj")[u]: twodegree[u] += deg[v]
    return twodegree
```

== DPV 3.13 — Undirected vs. directed connectivity

*(a) Every connected undirected graph with at least two vertices has a vertex whose removal leaves it connected.*

*Proof.* Run DFS from an arbitrary root $r$. Let $v$ be a leaf of the DFS tree (a vertex with no children). Removing $v$ leaves the other vertices connected: every other vertex can still reach the root through tree edges, and the root-to-any-vertex paths never need $v$, because $v$ is a leaf (in an undirected DFS there are no cross edges; back edges only go to ancestors). Hence $G - v$ is connected. $square$

*(b) A strongly connected digraph where removing any single vertex leaves it not strongly connected.*

Take a directed cycle $1 -> 2 -> dots -> n -> 1$. Removing any vertex $k$ leaves the path structure $k+1 -> dots -> n -> 1 -> dots -> k-1$, which cannot go back, so the remainder is not strongly connected; the cycle itself is strongly connected.

*(c) Two strongly connected components of a directed graph such that no single added edge makes the graph strongly connected.*

Take two disjoint directed cycles $C_1$ and $C_2$, with a single extra vertex and edge that prevents a single added edge from linking them: the simplest example is the graph consisting of two directed cycles with no other edges; any one added edge can point from one cycle to the other but not both ways, so the graph is not strongly connected. (The undirected analogue always works because one edge can join two components.)

== DPV 3.16 — Minimum number of semesters

*Problem.* Course prerequisites form a DAG $G$ (edge $v -> w$ means $v$ is a prerequisite of $w$). A student may take any number of courses per semester; find the minimum number of semesters to finish all courses.

*Solution.* This is exactly the length of a longest path in the DAG. Use a topological sort and dynamic programming:
$
  "sem"[w] = max("sem"[w], "sem"[v]+1) " for every edge " v -> w,
$
with $"sem"[v]=1$ initially. The answer is $max_v "sem"[v]$. Courses at distance $k$ from the sources can all be taken in semester $k$, and no course can be taken earlier than its depth, so the minimum number of semesters is the depth of the DAG.

```text
Semesters(G):
    topological order (Kahn): queue of zero in-degree vertices
    sem[v] = 1 for all v
    while queue not empty:
        u = dequeue; for w in upright("Adj")[u]:
            sem[w] = max(sem[w], sem[u] + 1); indeg[w] -= 1
            if indeg[w] == 0: enqueue(w)
    return max(sem)
```

*Complexity.* $O(n+m)$.

== DPV 3.18 — Ancestor queries

*Problem.* Preprocess a rooted tree so that "is $u$ an ancestor of $v$" is answered in $O(1)$ after $O(n)$ preprocessing.

*Solution.* Run a DFS from the root and record `tin[v]` and `tout[v]`, the DFS entry and exit times. Then $u$ is an ancestor of $v$ if and only if
$
  "tin"[u] <= "tin"[v] < "tout"[u].
$
Preprocessing is a single DFS, $O(n)$; each query is two comparisons, $O(1)$.

== DPV 3.24 — Hamiltonian path in a DAG

*Problem.* Does a DAG contain a directed path visiting every vertex exactly once?

*Solution.* By a theorem of the course, a DAG has a Hamiltonian path iff, for its unique topological order $v_1,...,v_n$, every consecutive pair $(v_i,v_(i+1))$ is an edge (adjacent). Proof: if such a path exists it must follow the topological order, because no edge can go from a later vertex to an earlier one; conversely the path $v_1 -> v_2 -> dots -> v_n$ visits all vertices exactly once. So: compute a topological order (Kahn, $O(n+m)$) and check the $n-1$ consecutive pairs with a hash-set of edges or by marking successors. Total $O(n+m)$.

= Interesting problems

== DPV 3.23 — Counting paths in a DAG

*Problem.* Count the different directed paths from $s$ to $t$ in a DAG.

*Solution.* Process vertices in topological order. Let `cnt[v]` be the number of $s -> v$ paths. Initialize `cnt[s]=1`, `cnt[v]=0`. For every $v$ in topological order and every edge $(v,w)$:
$
  "cnt"[w] += "cnt"[v].
$
Then `cnt[t]` is the number of $s$-$t$ paths; this is exact because the paths to $w$ are partitioned by their last edge, and each path to $v$ extends to a path to $w$. Time $O(n+m)$; the counts can be reduced modulo a large prime if needed.

== DPV 3.27 — Pairing odd-degree vertices with edge-disjoint paths

*Problem.* In any undirected graph, pair up the vertices of odd degree and find paths between each pair so that all these paths are edge-disjoint.

*Solution.* Euler's theorem: every vertex of a connected graph has even degree (the number of odd-degree vertices is even). Add a new vertex $x$ and new edges $x a$ for every odd-degree vertex $a$; then all degrees are even, so the graph (after ignoring isolated vertices) has an Eulerian circuit, which traverses every edge exactly once (in particular, every new edge). Removing the edges at $x$ splits the circuit into edge-disjoint paths linking consecutive odd vertices; each path uses a distinct set of edges. Hence the paths are edge-disjoint and pair up the odd vertices. Time $O(n+m)$ by Hierholzer's algorithm.

== DPV 3.26 — Euler tours

*(a) An undirected graph has an Eulerian tour iff all degrees are even.*

_($arrow.r.double$)_ Each time the tour passes a vertex it uses two distinct edges (one in, one out), and each edge is used once, so the degree of every visited vertex is even.

_($arrow.l.double$)_ Proof by Hierholzer's algorithm. Start from any vertex and follow a trail until returning; since all degrees are even, a trail can never get stuck except at the start. Remove the cycle and repeat on the remaining edges, splicing the cycles together; all edges are covered. The connectedness of all non-isolated vertices is required. $square$

For the seven bridges of Königsberg the four land masses have degrees $3,3,3,5$; all are odd, so no Eulerian tour exists.

*(b) Eulerian path (not closed).* An Eulerian path exists iff the graph is connected (on non-isolated vertices) and exactly $0$ or $2$ vertices have odd degree. If $0$, any Eulerian tour works; if $2$, add a temporary edge between the odd vertices, find an Eulerian tour, and delete the edge.

*(c) Directed analogue.* A strongly connected directed graph has a closed Eulerian tour iff $"indeg"(v)="outdeg"(v)$ for every $v$. For an open Eulerian path, allow exactly one vertex with $"outdeg"="indeg"+1$ (the start) and one with $"indeg"="outdeg"+1$ (the end). The proof is the same with "in/out" degrees, using Hierholzer on directed edges.

== CLRS 22-4 — Reachability and minimum labels

*Problem.* Each vertex $u$ has a unique label $L(u) in {1,...,|V|}$; compute for every $u$ the minimum label among all vertices reachable from $u$ (including $u$).

*Solution.* Compute the strongly connected components (Kosaraju or Tarjan) in $O(V+E)$. Contract each SCC to one super-node; the condensation is a DAG. For each super-node $c$, let $m[c]$ be the minimum label among its vertices. Process the condensation DAG in reverse topological order:
$
  m[c] = min(m[c], min("m"[c'] " over outgoing successors" c')).
$
Because the condensation is a DAG, processing in reverse topological order computes the minimum over all reachable super-nodes. Finally set $"min"[u] = m["scc"[u]]$ for every vertex. The running time is $O(V+E)$.

== CLRS 22-3 — Euler tour in a strongly connected digraph

*(a) A strongly connected digraph has an Euler tour iff indegree equals outdegree at every vertex.* Every visit to a vertex enters and leaves it once, so each edge is paired with one incoming and one outgoing edge, giving equality. Conversely, with equal in- and out-degrees, Hierholzer's algorithm starting from any vertex never gets stuck before returning to the start, and strong connectivity guarantees every edge is eventually included. 

*(b) $O(E)$ algorithm:*

```text
EulerTour(G):
    stack = [r]; path = []
    while stack not empty:
        u = stack.top()
        if Adj[u] is not empty: stack.push(Adj[u].pop())
        else: path.append(stack.pop())
    return reverse(path)
```

Each edge is pushed exactly once and popped exactly once, so the running time is $O(V+E)$; this is the "very simple program" of the remark.

== DPV 3.28 — 2SAT

The instance is $(x_1 or not x_2) and (not x_1 or not x_3) and (x_1 or x_2) and (not x_3 or x_4) and (not x_1 or x_4)$.

*(a) All satisfying assignments.* Set $x_1=x_2=x_3=x_4$: all five clauses are satisfied. Also $x_1=not x_2$, and $x_3=not x_4$: e.g. $x_1=0, x_2=1, x_3=1, x_4=0$ satisfies all clauses. The full set of satisfying assignments (out of $2^4$) is
$
  (x_1,x_2,x_3,x_4) in {(1,0,0,1), (1,1,0,1), (1,1,1,0), (0,1,0,1), (0,1,1,0), (1,0,1,0)}.
$
*(b) Unsatisfiable instance with four variables.*
$
  (x_1 or x_2) and (x_1 or not x_2) and (not x_1 or x_2) and (not x_1 or not x_2)
$
forces $x_1$ both true and false, so it is unsatisfiable. (With only two variables it is minimal; add dummy variables in tautologies if four are needed: $(x_3 or not x_3)$ etc. do not change satisfiability.)

*(c) Implication graph.* Each clause $(a or b)$ gives edges $not a -> b$ and $not b -> a$. For the example, the graph has nodes ${x_i, not x_i}$ and edges from each negated literal to its partner.

*(d) If some SCC contains both $x$ and $not x$, then $I$ is unsatisfiable.*

Suppose an assignment satisfies $I$. Then for each clause, at least one literal is true, and the implication edges are sound: if $not a$ is true then $a$ is false and $b$ is true. Hence along any path of implications, the truth of the start forces the truth of the end. Since $x$ and $not x$ lie on a common cycle, $x -> not x$ and $not x -> x$ both exist, so $x$ true forces $not x$ true (contradiction), and $x$ false forces $not x$ false (contradiction). Hence no assignment exists. $square$

*(e) Conversely, if no SCC contains a literal and its negation, $I$ is satisfiable.*

Assign, in reverse topological order, the literal of the *sink* SCC to true and its negation to false; delete both. Because the negated SCC is the source partner, no clause is violated: for each clause $(a or b)$ with edge $not a -> b$, the SCC of $not a$ reaches the SCC of $b$, so $not a$ must have been assigned after (or in the same SCC as) $b$. When the sink containing $b$ is processed, either $b$ is set true (clause satisfied) or $b$ was already set false, in which case $not a$ was set true earlier (also satisfied). Iterating over all pairs yields a consistent assignment. $square$

*(f) Linear time.* Building $G_I$ takes $O(n+m)$, SCC decomposition takes $O(n+m)$, so 2SAT is decidable in linear time.

== Remark — the very simple Euler tour program

The remark on the original sheet is answered by directed Hierholzer above: iterative DFS with an edge stack, $O(E)$ time.
