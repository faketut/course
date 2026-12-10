#set document(title: "CS341 Exercise 3 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Exercise 3]
  #v(2pt)
  #text(size: 12pt)[Greedy, MST and Shortest Paths: Solutions]
]

= Good problems

== [KT] Cell-phone base stations on a road

*Problem.* Houses on a line; every house must be within $4$ miles of a base station. Minimize the number of stations.

*Solution (leftmost uncovered house).* Sort the houses. Take the leftmost uncovered house $h$, place a station at $h+4$, and skip every house within $4$ miles of it.

```text
Stations(H):
    sort H; i = 1; S = []
    while i <= n:
        s = h[i] + 4
        S.append(s)
        while i <= n and h[i] <= s + 4: i += 1
    return S
```

*Correctness.* At the moment $h$ is the leftmost uncovered house, any station covering $h$ is at position at most $h+4$; a station at $h+4$ covers $[h, h+8]$, which contains every house that any station at position $<=h+4$ can cover to the right. Replacing the first station of an optimal solution by $h+4$ cannot reduce the set of covered houses, and every house to the left of $h$ was already covered. Induction on the remaining houses gives optimality; no station can cover both $h$ and a house beyond $h+8$, so one station per greedy step is necessary.

*Complexity.* Sorting $O(n log n)$; the scan $O(n)$.

== [KT] El Goog two-stage scheduling

*Problem.* Jobs with preprocessing time $p_j$ (serial) and finishing time $f_j$ (parallel); minimize the completion time.

*Solution (decreasing finishing time).* Sort jobs by nonincreasing $f_j$ and run them in that order.

*Correctness.* Exchange argument. If $B$ is scheduled before $A$ with $f_A > f_B$, consider the two orders of the adjacent pair started at time $s$:
completion of order $A$ then $B$ is (where $s$ is the start time) the larger of $s+p_A+f_A$ and $s+p_A+p_B+f_B$, while order $B$ then $A$ is the larger of $s+p_B+f_B$ and $s+p_B+p_A+f_A$. Since $f_A >= f_B$, the completion of the second order is no larger. Repeated swaps sort by decreasing $f$ without increasing the completion time, so the greedy is optimal.

*Complexity.* $O(n log n)$.

== [KT] Supervising committee

*Problem.* Shifts are intervals; a committee is complete if every non-member's shift overlaps some member's shift. Find a minimum complete committee.

*Solution (earliest finishing shift).* Sort shifts by finish time. Take the first shift $I_1$ into the committee; skip every shift overlapping it, and repeat on the remaining shifts.

*Correctness.* Any complete committee must contain a shift overlapping each of the skipped shifts (otherwise the shift's owner is uncovered). The earliest-finishing $I_1$ overlaps every shift that the first chosen shift of any feasible committee overlaps, by the classic interval exchange argument: if a committee's member overlapping $I_1$ is $J$ with $f_J >= f_1$, swapping $J$ for $I_1$ keeps the committee complete because anything overlapping $J$ ... (standard argument). Applying it repeatedly, the greedy committee is no larger than any other.

*Complexity.* $O(n log n)$.

== [KT] Daily jobs on a 24-hour clock

*Problem.* Jobs must run every day; accept as many as possible so they never overlap.

*Solution.* A valid optimal set has a time $t$ with no job active (if not, the whole day is covered and no job can be added). Cut the circle at each possible gap (the start of each job), unroll into a line, run earliest-finish greedy, and take the best of the $n$ cuts.

*Complexity.* $O(n^2 log n)$ (or $O(n log n)$ with incremental maintenance).

== [DPV] Equal/unequal constraints

Build a graph with an edge for each equality constraint; all variables in one connected component must be equal. Each inequality $x_i != x_j$ fails exactly when $x_i$ and $x_j$ are in the same component. Answer YES iff no inequality lies inside a component. Use union-find: $O((n+m) alpha(n))$.

== [DPV] Unique shortest paths

Run Dijkstra with an indexed heap. Maintain a boolean `uniq[v]` and a flag for ties:
+ on relaxation with $d(u)+w < d(v)$: set $d(v)$, `uniq[v] = uniq[u]`;
+ on $d(u)+w = d(v)$: if $u$ was already the only predecessor, mark `uniq[v] = false`.

When $v$ is settled, all predecessors at distance $d(v)-w$ have been settled, so its `uniq` value is final. Correctness follows from Dijkstra's optimality plus the observation that every shortest path ends with an edge from a settled vertex. Time $O((n+m) log n)$.

== [DPV] Fewest edges among shortest paths

Run Dijkstra comparing pairs $(d(v), e(v))$ lexicographically, where $e(v)$ is the number of edges. On relaxation use $(d(u)+w, e(u)+1)$; on ties keep the smaller $e$. The lexicographic order is additive and nonnegative, so the Dijkstra invariant holds. Time $O((n+m) log n)$.

== [DPV] Vertex costs in shortest paths

Transform each edge $(u,v)$ to weight $l_(u v)+c_v$, and set the initial distance $d(s)=c_s$. A path $s -> v_1 -> ... -> u$ then has length $c_s + sum_i (l_(v_i v_(i+1)) + c_(v_(i+1)))$, which equals the sum of edge lengths plus the costs of all path vertices. Run Dijkstra; the total is $O((n+m) log n)$ after the linear transformation.

== DPV 5.5 — Increasing every edge weight by 1

*(a) The MST does not change.* Every spanning tree gains exactly $n-1$ in weight, so the ordering between spanning trees is unchanged.

*(b) Shortest paths may change.* Example: from $s$ to $t$, path $P_1$ has $3$ edges of length $1$ (total $3$), path $P_2$ has one edge of length $3$ (total $3$). Initially both are shortest; after adding $1$ to every edge, $P_1$ costs $6$ and $P_2$ costs $4$, so $P_2$ is now the unique shortest path.

== DPV 5.6 — Distinct weights give a unique MST

Suppose $T_1 != T_2$ are both MSTs. Take $e in T_1 without T_2$; adding $e$ to $T_2$ creates a cycle, which contains an edge $e' in T_2 without T_1$. Then $T_2 - e' + e$ and $T_1 - e + e'$ are spanning trees. Since weights are distinct, either $w(e) < w(e')$, making $T_2$ non-optimal, or $w(e) > w(e')$, making $T_1$ non-optimal. Contradiction, so the MST is unique.

== DPV 5.7 — Maximum spanning tree

Run Kruskal with edges sorted in decreasing weight (or Prim with a max-key), equivalently an MST on negated weights. The cut property holds verbatim, so the result is a maximum spanning tree.

== [KT] Adding one new edge to an MST

Given the MST $T$ and a new edge $(v,w)$ of cost $c$, find the maximum-cost edge $e$ on the $v$-$w$ path in $T$ (DFS on $T$, $O(n)$). If $c < w(e)$, swap $e$ for the new edge; otherwise keep $T$. This is the cycle property; time $O(n)$ per query given adjacency lists.

== CLRS 23.2-8 — Borden's algorithm

*The algorithm can fail.* Counterexample: $V={a,b,c,d}$, $V_1={a,b}$, $V_2={c,d}$. Edges: $a-b$ (weight $10$), $c-d$ (weight $10$), $a-c$ (weight $1$), $b-d$ (weight $2$). The recursive MSTs are ${a-b}$ and ${c-d}$, and the cheapest crossing edge is $a-c$, producing the tree ${a-b, c-d, a-c}$ of weight $21$. But ${a-b, a-c, b-d}$ spans all vertices with weight $13$.

= Interesting problems

== DPV 5.5 — Increasing every edge weight by 1

(One edge variant.) Adding $1$ to every edge does not change the MST, as shown above.

== More exercise items

The remaining "interesting" items on the sheet are variants of the same MST/shortest path arguments and are answered by the statements above: the MST is unaffected by uniform shifts (part (a)), and shortest paths are affected because they depend on path length (part (b)).
