#set document(title: "CS341 Homework 2 Solutions")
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
  #text(size: 18pt, weight: "bold")[CS 341 Homework 2]
  #v(2pt)
  #text(size: 12pt)[Complete Solutions]
]

= 1. Programming Problem: Sokoban (20 marks)

== Problem summary

A room is an $M times M$ grid with walls `X`, storage locations `O`, Bob `B`, vacant tiles `-`, and $N<=3$ boxes. Bob pushes a box by stepping into it (the tile beyond must be free) and, in this variant, may also *pull* a box: Bob steps away from an adjacent box and the box moves into Bob's previous tile. Output a shortest sequence of moves (each `U/D/L/R` or `UP/DP/LP/RP`) that places the boxes on the storage tiles. With $3<=M<=13$ and $N<=3$, there are at most $11^3 = 1331$ box placements and at most $169$ Bob positions, so the state space is at most $169 times 1331 approx 2.25 times 10^5$ states.

== Solution

The state is `(bob, sorted tuple of box positions)`; a state is final when the set of box positions equals the set of storage locations.

Build the state graph implicitly and run BFS from the initial state; BFS gives a shortest move sequence. The neighbour states are generated as follows:

+ For each direction $d$: if the target tile is free (a vacant tile or a storage tile), move Bob.
+ *Push:* if Bob's target tile holds a box and the tile beyond the box is free, the box moves to the tile beyond and Bob moves into the box's old tile.
+ *Pull:* for a box adjacent to Bob in direction $d$, Bob moves opposite to the box (to the tile on the other side from the box) and the box moves to Bob's previous tile, provided Bob's target tile is free and the pull option is chosen.

```text
Sokoban(M, grid, boxes):
    start = (bob, sorted(boxes))
    goal  = sorted(storage locations)
    dist  = {start: 0}
    prev  = {start: (None, None, None)}
    Q = queue([start])
    while Q not empty:
        s = Q.dequeue()
        if s.boxes == goal:
            path = []
            while prev[s][0] != None:
                s0, move = prev[s][0], prev[s][1]
                path.append(move); s = s0
            return reverse(path)
        for (t, move) in Neighbours(M, grid, s):
            if t not in dist:
                dist[t] = dist[s] + 1
                prev[t] = (s, move, None)
                Q.enqueue(t)
```

`Neighbours` enumerates up to $4$ plain moves, up to $4$ pushes, and up to $4$ pulls per state.

*Correctness.* BFS explores states in order of increasing number of moves. Every legal game move corresponds to exactly one edge of the state graph and vice versa (the rules above enumerate all legal successors), and the goal test is exactly "all boxes on storage tiles". Hence the first time BFS reaches a goal state, the recorded move sequence is a legal sequence and has minimum length.

*Complexity.* The state space has at most $M^2$ Bob positions and at most $binom(M^2, N)$ box placements, which is at most $169 dot 1331$ for $M<=13$ and $N<=3$. Each state has at most $12$ successors, and transitions are constant time with a precomputed tile array. The time is $O(M^2 dot binom(M^2,N))$, which is bounded by a small constant times $10^5$ operations; the space is the same.

*Sample check.* `1 7`, box at $(3,4)$, grid `X-B--OX`, gives the box one tile to the left of Bob; the shortest solution is "R R" (push the box twice onto the `O`), as required.

= 2. Written Problem: Tree Diameter (10 marks)

== Algorithm

Two BFS traversals:

```text
TreeDiameter(T):
    u = BFS(T, arbitrary vertex) returns farthest vertex from the root
    x = farthest vertex from the root of the first BFS
    y, d = BFS from x: farthest vertex from x and its distance
    return d
```

*Correctness.* Let $P$ be a longest path with endpoints $a,b$ and length $D$. For any vertex $u$, let $x$ be a farthest vertex from $u$. We show that $x$ is an endpoint of some diameter. Let $r$ be the root of the first BFS. 

*Claim.* For every vertex $r$, if $x$ is farthest from $r$, then $x$ is an endpoint of a diameter.

*Proof sketch.* Let $a-b$ be a diameter and let $m$ be the point where the path from $r$ meets it (the unique projection). Writing $h_r(v)=d(r,v)$, for the farthest vertex $x$ we have $h_r(x)>=h_r(a)>=h_r(m)+d(m,a)$. If the path from $r$ to $x$ leaves the diameter before $m$, a standard projection argument shows $d(x,b)>=d(a,b)$, and since $a,b$ is a diameter, equality holds and $x-b$ is a diameter; if it leaves after $m$, the symmetric argument gives $d(x,a)>=D$. In both cases $x$ is a diameter endpoint. (Formally one splits at the projection $m$ and uses the triangle equalities in a tree.) $square$

Then the third BFS from the diameter endpoint $x$ finds the farthest vertex $y$, with $d(x,y)>=D$ since $b$ is such a vertex and $D$ is maximal, so $d(x,y)=D$ and $d=D$. The returned distance is therefore the diameter.

== Complexity

Three BFS traversals take $O(n+m)=O(n)$ time on a tree with $m=n-1$; the queue space is $O(n)$.

= 3. Written Problem: One-Way Streets (10 marks)

== Modeling

Model the city as an undirected graph $G=(V,E)$: intersections are vertices and streets are edges. Making every street one-way corresponds to orienting every edge. The problem asks for a strongly connected orientation of $G$.

== Algorithm

*Robbins' theorem.* An undirected graph has a strongly connected orientation iff it is connected and has no bridge.

```text
OrientStreets(G):
    if G is disconnected: return NO          # DFS check, O(n+m)
    run DFS from an arbitrary root r, recording discovery time t_0[v] and parent
    low[v] = t_0[v]
    for every back edge (v,w): low[v] = min(low[v], t_0[w])
    process vertices in reverse postorder:
        for each tree child u of v: low[v] = min(low[v], low[u])
    E1 = empty list
    for every edge (v,w) with t_0[v] < t_0[w]:       # tree and forward edges
        if low[w] > t_0[v]: return NO                # (v,w) is a bridge
        add v -> w to E1
    for every non-tree edge (v,w) with t_0[v] > t_0[w]:   # back edges
        add v -> w to E1
    return YES and E1
```

Equivalently, orient every tree edge from parent to child and every back edge from descendant to ancestor. (If DFS finds multiple back edges forming the "return" of an ear, the same orientation yields a strongly connected graph.)

== Correctness

_If a bridge exists._ Removing a bridge $e$ disconnects $G$ into two parts. Any orientation of $e$ points into one part and cannot be traversed back, so no strongly connected orientation exists.

_If no bridge exists._ By Robbins' theorem the graph has a strongly connected orientation. A direct construction: run DFS and orient every tree edge away from the root; for every non-tree edge, direct it from the deeper endpoint to the shallower one (a back edge points "up"). Take any vertex $v$ and its DFS subtree. Since $G$ has no bridges, $upright("low")[v] <= t_0[p(v)]$, so there is a back edge from a descendant of $v$ (possibly $v$ itself) to a vertex outside the subtree of $v$, i.e. to a proper ancestor of $v$. Repeatedly escaping to the root shows every vertex can reach the root, and following tree edges shows the root reaches every vertex; hence the orientation is strongly connected.

== Complexity

DFS, the low-link computation, and the orientation of every edge each take $O(n+m)$ time; the storage is $O(n+m)$.

= 4. Written Problem: Directed Odd Cycle (10 marks)

== Algorithm

A directed graph has a directed odd cycle iff some closed walk has odd length. The standard method builds the doubled graph $G'$ with two copies $v_0, v_1$ of every vertex; for every edge $u -> v$, add $u_0 -> v_1$ and $u_1 -> v_0$. A path in $G'$ from $v_0$ to $v_1$ corresponds to a directed walk of odd length in $G$, and vice versa.

```text
HasOddCycle(G):
    build G' with 2n vertices and 2m edges
    for each v in V: if v1 is reachable from v0 in G':
        return YES        # a walk v -> ... -> v of odd length
    return NO
```

Reachability in $G'$ from all $v_0$ at once (a single DFS/BFS from a super-source connected to all $v_0$, or $n$ searches) costs $O(n(n+m))$ for the naive version. To achieve $O(n+m)$, use SCCs of $G'$: compute the SCC decomposition of $G'$ in $O(n+m)$; there is an odd closed walk through $v$ iff $v_0$ and $v_1$ lie in the same SCC.

Any odd closed walk contains an odd simple cycle (take a shortest, then it is simple), and a simple odd cycle is detected by the doubled graph.

== Correctness

If $G$ has a directed odd cycle $v_1 -> v_2 -> dots -> v_(2k+1) -> v_1$, lifting it to $G'$ starts at $(v_1)_0$ and ends at $(v_1)_1$, so $(v_1)_0$ and $(v_1)_1$ are strongly connected. Conversely, any path in $G'$ from $v_0$ to $v_1$ projects to a closed walk of odd length in $G$, and every odd closed walk contains an odd cycle. Hence the answer YES iff $G$ has a directed odd cycle.

== Complexity

Building $G'$ is $O(n+m)$; SCC decomposition (Kosaraju or Tarjan) is $O(n+m)$; comparing the SCC labels of $v_0$ and $v_1$ is $O(n)$. Total $O(n+m)$.
