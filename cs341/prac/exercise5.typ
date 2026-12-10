#set document(title: "CS341 Exercise 5 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Exercise 5]
  #v(2pt)
  #text(size: 12pt)[Flows and NP-completeness: Solutions]
]

= Good problems

== DPV 8.7 — 3SAT with each variable at most three times

*Problem.* 3SAT instances where every clause has three literals and every variable occurs at most three times; decide satisfiability in polynomial time.

*Solution.* Build a bipartite graph: clauses on the left, variables on the right, with an edge for every occurrence. Each clause-vertex has degree exactly $3$, each variable-vertex degree at most $3$. By the hint (Exercise 7.30, the "matching in a regular bipartite graph" result: a bipartite graph where every vertex on one side has the same degree $d$ and the other sides have degree at most $d$ has a matching saturating the first side), there is a matching $M$ saturating all clauses: each clause is matched to one of its variables.

Now assign each variable the value "true" if some clause matched it through a *positive* occurrence, and "false" if matched through a *negative* occurrence. Every clause has at least one literal (the matched positive occurrence is satisfied; if the match is a negated literal, set the variable false so the literal is satisfied). Since every clause is matched, its matched occurrence becomes a satisfied literal under this assignment (if variables get conflicting demands, a clause matched positively forces the variable true, which does not hurt other positive clauses; a variable cannot be required both true and false by matching, because each variable is matched at most once).

Therefore the instance is always satisfiable, and the algorithm is: compute the matching with Hopcroft–Karp and construct the assignment.

*Complexity.* Building the graph is $O(n+m)$; matching is $O(m sqrt(n+m))$ (or the simpler augmenting-path version $O(V E)$). Polynomial.

== [KT] Cycle Cover

*Problem.* A cycle cover is a set of vertex-disjoint cycles covering all vertices of a directed graph. Decide if one exists.

*(a) Polynomial solution.* Split each vertex $v$ into $v^"in"$ and $v_"out"$. A directed cycle cover corresponds exactly to a perfect matching in the bipartite graph between $V^"out"$ and $V^"in"$, with an edge $u^"out" -> v^"in"$ for every arc $(u,v)$. Since every vertex needs exactly one incoming and one outgoing arc in a cycle cover, a cycle cover exists iff a perfect matching exists, which is decidable in polynomial time with Hopcroft–Karp. The cycles are recovered by following the matched arcs.

*(b) Cycles of at most three edges is NP-complete.* Reduce from 3-dimensional matching (3DM) or Hamiltonian cycle: cover each vertex by either a 2-cycle (mutual arcs) or a 3-cycle; the 3-cycles correspond to triples of a 3DM. The reduction is polynomial, so deciding if the graph has a cycle cover in which each cycle has at most three edges is NP-complete.

== CLRS 26.2-11 — Edge connectivity via flows

*Problem.* The edge connectivity of an undirected graph is the minimum number of edges whose removal disconnects it. Compute it with at most $|V|$ max-flow computations.

*Solution.* Fix any vertex $s$. For every other vertex $t$, build the directed network with each undirected edge ${u,v}$ replaced by two arcs $(u,v)$ and $(v,u)$ of capacity $1$, and compute the maximum $s$-$t$ flow. By the max-flow min-cut theorem, that value is the minimum $s$-$t$ cut size. Let $k=min_t f(s,t)$. Since some minimum disconnecting set isolates a vertex $t$ from $s$, its size is the minimum $s$-$t$ cut for that $t$ (when the graph contains $t$), and every $s$-$t$ cut is a disconnecting set. So $k$ equals the edge connectivity. Each network has $O(V)$ vertices and $O(E)$ edges, and we compute at most $|V|-1$ flows.

== CLRS 26-4 — Updating maximum flow

*(a) Increasing the capacity of one edge $(u,v)$ by 1.* Recompute the residual graph $G_f$ of the current maximum flow. If there is an augmenting $s$-$t$ path in $G_f$ after increasing the residual capacity of $(u,v)$ by $1$, augment one unit along it; then the flow is maximum in the new network. If no such path exists, the flow remains maximum. Finding the path is BFS/DFS, $O(V+E)$.

*(b) Decreasing the capacity of one edge $(u,v)$ by 1.* If the current flow on $(u,v)$ is at most the new capacity, nothing changes. Otherwise the flow on $(u,v)$ must be reduced by one unit. Send one unit back along a path from $u$ to $v$ in the residual graph (or from $v$ to $u$ in $G_f$); this restores feasibility and the max-flow/min-cut argument shows the result is maximum: after the reduction, the residual graph of the new flow either still has a path (so the value is the old maximum) or not (so it is the new maximum). Both cases take $O(V+E)$.

== DPV 7.19 — Verifying a maximum flow in linear time

*Problem.* Given a flow network and a proposed flow, decide in linear time whether it is a maximum flow.

*Solution.* First check feasibility: capacities (including reverse-flow bounds) and conservation at every vertex except $s,t$. This is $O(V+E)$. Then build the residual graph $G_f$ and run BFS from $s$; the flow is maximum iff $t$ is not reachable from $s$ (no augmenting path, by the max-flow min-cut theorem). Building $G_f$ and BFS are $O(V+E)$. Hence the whole check is linear.

== [KT] Deleting $k$ edges to minimize the maximum flow

*Problem.* Unit-capacity network, delete exactly $k$ edges to minimize the maximum $s$-$t$ flow.

*Solution.* Choose the edges to delete from a *minimum cut*: if the original max flow is $v$ and we delete $k$ edges, the best is obtained by deleting $min(k,v)$ edges of a minimum cut, i.e. $k$ arcs of a minimum $s$-$t$ cut, giving new flow value $max(0, v-k)$. Algorithm: compute a max flow (BFS augmenting paths, since capacities are unit); the min cut is the set of edges from the reachable set to the rest. Delete up to $k$ of those edges (smaller cuts first). If $k$ exceeds the cut size, delete the whole cut and then $k-v$ arbitrary further edges, leaving flow $0$.

*Correctness.* By the cut argument, removing any $k$ edges lowers the max flow by at most the number of removed edges of any cut, and the best is achieved by concentrating deletions in a minimum cut.

*Complexity.* Max flow with unit capacities takes $O(V E)$ (or $O(E^2)$ naive); the rest is linear.
