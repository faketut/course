#set document(title: "CS341 Practice Solutions")
#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.8in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10pt)
#set par(justify: true, leading: 0.65em, spacing: 0.7em)
#set heading(numbering: none, outlined: false)
#set raw(theme: none)

#let problem(title, body) = block(width: 100%)[
  #text(weight: "bold", size: 11pt)[#title]
  #v(2pt)
  #body
]

#align(center)[
  #text(size: 18pt, weight: "bold")[CS341 Midterm 1]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= Problem 1 (25 points) — True/False & Multiple Choice

== (i) True or False

+ *True.* If $f(n)=O(g(n))$ and $g(n)=O(h(n))$, then $f(n)=O(h(n))$: the composition of two upper bounds is an upper bound. Transitivity of big-$O$.

+ *True.* For $T(n)=2T(n/2)+n^2$, the recursion tree has $2 text(log) n$ levels and the work at level $i$ is $2^i (n/2^i)^2 = n^2/2^i$, so the total work is $n^2 (1+1/2+1/4+...)$; the top level (root) dominates and $T(n)=Theta(n^2)$.

+ *False.* Divide-and-conquer does not require equal split sizes. Algorithms such as quicksort, binary search over uneven search regions, and any unbalanced split (e.g. $T(n)=T(n/3)+2T(n/4)+O(n)$) are still divide-and-conquer.

+ *True.* The BFS distances depend only on the graph structure, not on the order in which adjacency lists are scanned; only the parent (and hence the tree) may change.

+ *False.* DFS returns the first path it finds in the DFS tree, which need not be shortest. Example: $E={s a, a t, s b, b c, c t}$. If DFS explores $a$ first, it finds the path $s -> a -> t$ of length $2$, the shortest one. But if DFS explores $b$ first, it goes $s -> b -> c -> t$, and by the time DFS looks at the edge $a -> t$, $t$ is already visited, so the first path found is $s -> b -> c -> t$ of length $3$. The first path found depends on the adjacency-list order, so it is not always shortest.

== (ii) Multiple Choice

+ $T(n)=T(n/3)+T(n/4)+n$. The total size shrinks by a factor $7/12$ per level, so the work $n(1+7/12+(7/12)^2+...)=Theta(n)$.
  *Answer: (D)* $Theta(n)$.

+ Increasing order: $sqrt(n)$, $(text(log) n)^3$, $n/text(log) n$, $n text(log) n$.
  *Answer: (C)*.

+ If $A[$mid$]>x$ and the array is strictly increasing, then all larger indices are also too large, so only $1...$mid$-1$ can contain $x$.
  *Answer: (A)*.

+ In BFS, every edge $(u,v)$ between reachable vertices satisfies $|d(u)-d(v)|<=1$.
  *Answer: (B)*.

+ For an undirected non-tree (back) edge $(u,v)$ in a DFS forest, one endpoint (the other one) is an ancestor of the other (the vertex with the larger discovery time is a descendant of the earlier one).
  *Answer: (B)*.

= Problem 2 (25 points) — Divide & Conquer: Undominated Points

A point $(x_p,y_p)$ is dominated if there is another point $(x_q,y_q)$ with $x_q > x_p$ and $y_q > y_p$. Points all have distinct $x$-coordinates.

== (i) Algorithm

Sort $P$ by $x$ in decreasing order: $p_1, p_2,...,p_n$ with $x_1>x_2>...>x_n$. This takes $O(n log n)$.
Split into the left (prefix) half and the right (suffix) half. Recursively:
#grid(columns: (1fr, 1fr), column-gutter: 12pt,
  [
    ```text
    Undominated(P):
      sort P by x decreasing
      return Merge(P)

    Merge(P):
      if |P| <= 1: return P
      split into A (first half), B (second half)
      UA = Merge(A)
      UB = Merge(B)
      return Combine(UA, UB)
    ```
  ],
  [
    ```text
    Combine(UA, UB):
      M = max y of UB   # UB sorted by x increasing
      out = []
      for p in UB: out.append(p)
      for p in UA:      # A has larger x
        if p.y > M: out.append(p)
      return out
    ```
  ],
)

In each call, after the recursion, $U_A$ and $U_B$ are lists of points not dominated by a point inside their own half. Each list is sorted by $x$ in decreasing order, which is also the order in which points are appended, so $U_B$ is additionally sorted by $x$ increasing. We take $M = max_(r in U_B) y_r$ (all $x$ of $U_B$ are smaller than every $x$ of $A$), copy $U_B$ into the output, and keep a point of $A$ iff its $y$ is strictly larger than $M$. If $U_B$ is empty, take $M = 0$.

Since $|U_B| <= |B|$ and $|U_A| <= |A|$, `Combine` does $O(|A|+|B|)$ work, so the recursion
$
  T(n) = 2T(n/2)+O(n) = O(n log n).
$

== (ii) Proof of Correctness

*Lemma (no survival).* If $p in A$ is dominated by some $q in B$, then $p$ has $y$-value at most $M$.

*Proof.* The dominating point $q$ has $y > y_p$, so $M = max_(r in B) y_r >= y_q > y_p$, hence $p.y <= M$ and $p$ is discarded. $square$

*Lemma (soundness).* Every point kept by the algorithm is not dominated by any point of $P$.

*Proof.* Induction on $n$. For $n<=1$ there is nothing to prove. For $n>=2$, let $p$ be a kept point. If $p in B$, then by the induction hypothesis $p$ is not dominated by any point of $B$. Points of $A$ have larger $x$, so a point of $A$ could dominate $p$ only if it were kept; but all kept points of $A$ have $y > M >= y_r$ for every $r in B$, hence $y > y_p$. Thus $p$ is not dominated by any kept point of $A$, and by the lemma above no discarded point of $A$ can dominate $p$ either. If $p in A$ is kept, then $p.y > M >= y_r$ for all $r in B$, so $p$ is not dominated by a point of $B$; points of $A$ have larger $x$ and hence cannot dominate $p$. $square$

*Lemma (completeness).* Every undominated point of $P$ is kept.

*Proof.* Let $p in P$ be undominated. If $p in B$, then $p$ is undominated within $B$, so by induction it is in $U_B$ and is copied to the output. If $p in A$, then $p$ is undominated within $A$, so it is in $U_A$. Since $p$ is undominated in $P$ and every point of $B$ has smaller $x$, no point of $B$ can dominate $p$, which means $y_p > M$; hence $p$ is kept by `Combine`. $square$

By the soundness and completeness lemmas, the output is exactly the set of undominated points of $P$. The output stays sorted by decreasing $x$, so every higher call can repeat the same argument.

= Problem 3 (25 points) — Graph Search

== (i) Algorithm

Input: connected undirected $G$, $s,t in V$. Output: all vertices on at least one $s$-$t$ path.

Key idea: compute the set $S$ of all vertices reachable from $s$; then compute the set $T$ of all vertices that can reach $t$; a vertex $v$ lies on an $s$-$t$ path iff $v in S inter T$.

```text
VerticesOnSTPaths(G, s, t):
    S, par_S = BFS(G, s)     # vertices reachable from s
    Gr = reverse(G)          # O(n+m)
    T, par_T = BFS(Gr, t)    # vertices that can reach t
    return S intersect T
```

While running BFS from $s$ we store `par_S[v]`, the BFS parent of $v$, which gives an $s -> dots -> v$ path. While running BFS from $t$ in the reversed graph $G_r$ we store `par_T[v]`, the BFS-tree parent of $v$ in $G_r$; in $G$, $v$ has an edge to `par_T[v]`, and following `par_T` from $v$ gives a path $v -> dots -> t$ in $G$.

== (ii) Proof of Correctness

_($arrow.r.double$)_ If $v in S$, following `par_S` gives a path $s -> dots -> v$. If $v in T$, following `par_T` gives a path $v -> dots -> t$. Concatenating them gives an $s$-$t$ walk through $v$, which contains an $s$-$t$ path through $v$ after removing cycles. Hence $v in S inter T$ lies on an $s$-$t$ path.

_($arrow.l.double$)_ If $v$ lies on an $s$-$t$ path $P$, the sub-path of $P$ from $s$ to $v$ gives reachability $v in S$, and the sub-path from $v$ to $t$ gives $v in T$. Hence $v in S inter T$.

Therefore the output is exactly the set of vertices on at least one $s$-$t$ path.

== (iii) Runtime Analysis

The two BFS traversals take $O(n+m)$ each; reversing the graph takes $O(n+m)$; the intersection takes $O(n)$. Total $O(n+m)$ time and $O(n+m)$ space.

= Problem 4 (25 points) — Long Path or Large Independent Set

Input: connected undirected $G$, integer $k$ with $2<=k<=n$. Output: either a simple path with at least $k$ vertices, or an independent set with at least $ceil(n/(k-1))$ vertices.

== (i) Algorithm

Run a depth-first search from an arbitrary root $r$ and record, for every vertex, its depth (the number of tree edges on the root path).

```text
LongPathOrIndependentSet(G, k):
    run DFS from an arbitrary root r
    depth[v] = DFS depth of v for every v
    d = max depth of the DFS tree
    if d+1 >= k:                       # at least k levels
        pick a deepest vertex v
        output the root-to-v tree path
    else:                              # at most k-1 levels
        divide the vertices into classes by depth
        pick a depth L with the most vertices
        output all vertices with depth[v] = L
```

If the DFS tree has at least $k$ levels (depth at least $k-1$), any root-to-deepest-leaf tree path is a simple path with at least $k$ vertices. Otherwise the vertices are partitioned into exactly $k-1$ classes (the possible depths $0,...,k-2$), so some class contains at least $ceil(n/(k-1))$ vertices.

== (ii) Proof of Correctness

*Lemma.* In a DFS tree, there is no edge between two vertices at the same depth.

*Proof.* Suppose $u,v$ at the same depth were adjacent, and WLOG $u$ is discovered first. At the moment DFS explores the edge $u v$, vertex $v$ is undiscovered (if it had been discovered, it would be an ancestor of $u$, contradicting equal depth). Hence DFS makes $v$ a child of $u$, so $"depth"[v]="depth"[u]+1$, a contradiction. $square$

*Output is valid.* Every edge joins vertices at different depths, so all vertices of one fixed depth form an independent set. Its size is at least $ceil(n/(k-1))$ by the case analysis above, and a root-to-leaf tree path is simple with at least $k$ vertices.

*Correctness of the either/or.* One of the two cases always occurs: either $d+1 >= k$, producing a path, or $d+1 <= k-1$, producing an independent set of the required size.

== (iii) Runtime Analysis

One DFS is $O(n+m)$, counting the levels is $O(n)$, and outputting either set is $O(n)$. Total $O(n+m)$ time and $O(n)$ extra space.


