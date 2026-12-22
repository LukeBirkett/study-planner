**_| [Canvas Page](https://canvas.sussex.ac.uk/courses/39278/pages/overview-week-8?module_item_id=1685520) | [Video Lecture](https://sussex.cloud.panopto.eu/Panopto/Pages/Viewer.aspx?id=50c157bf-db37-421d-b407-b50800d64560) |_**
This week we will introduce some graph/network theory including depth first search, breadth first search and Dijkstra's algorithm to solve the all pairs shortest paths problem. We will then consider how social media networks can be modelled as graphs and look at the problem of finding communities of users in such networks.

---
#### Learning Outcomes
- Understand breadth first search, depth first search, Dijkstra's algorithm.
- Understand the concept of betweenness and be able to calculate it on small networks.
- Understand and be able to apply the Girvan-Newman algorithm for calculating betweenness on small networks.
---
## Background Reading
- LRU Chapter 7 and Chapter 10
- CLRS Chapters 22-25
- Girvan-Newman algorithm [original paper](https://www.pnas.org/doi/10.1073/pnas.122653799)

---
# Lecture
- **_| [[lecture 8.pdf]] |_**
#### Content
1. [[#Graph/Networks]]
	- [[#Other Terminology]]
2. [[#Representing Graphs]]
	- [[#Adjacency Matrix Representation (Characteristic)]]
	- [[#Adjacency list representation]]
3. [[#Breadth-First Search]]
	- [[#Code Implementation]]
		- [[#Initialisation]]
		- [[#Iteration]]
	- [[#Breadth-first search output]]
	- [[#Breadth-first search analysis]]
4. [[#Depth-first search]]
	- [[#Pros and Cons]]
5. [[#Dijkstra's Algorithm]]
	- [[#Example]]
	- [[#Output/Result]]
6. [[#Identifying Communities of Users]]
	- [[#Betweenness]]
7. [[#Girvan-Newman Algorithm]]
	- [[#The 3 Steps of Girvan-Newman]]
		- [[#Step 1 BFS from Root `A` (Top-Down)]]
		- [[#Step 2 Count Shortest Paths (Top-Down)]]
		- [[#Step 3 Push Credit Back Up the Tree (Bottom-Up)]]
		- [[#Repeat]]
		- [[#Edge Remove (Using Edge Betweeness)]]
	- [[#Analysis of Girvan-Newman Algorithm]]
---
## Graph/Networks
Informally, a graph is a set of objects and a set of connections between them.

More formally:
- The objects are referred to as vertices (or nodes). 
- The connections are referred to as edges (or arcs). 
- A graph G is the pair $(V,E)$ where $V$ is a finite set of vertices and E is a binary relation on $V$.

| **Graph Type**       | **Relationship / Direction** | **Edge Weight**                               | **Example / Key Detail**                                              |
| -------------------- | ---------------------------- | --------------------------------------------- | --------------------------------------------------------------------- |
| **Undirected Graph** | Symmetric (two-way)          | Optional (can be weighted or unweighted)      | A connection from `1` to `2` also means a connection from `2` to `1`. |
| **Directed Graph**   | Asymmetric (one-way)         | Optional (can be weighted or unweighted)      | Connections have a specific direction from one object to another.     |
| **Weighted Graph**   | Symmetric or asymmetric      | Required (each edge has an associated weight) |                                                                       |
##### Other Terminology
- $v$ is **adjacent** to $u$ is there is an edge $(u,v)$
- A path from $v_0$ to $v_k$ is a sequence of vertices $<v_0,v_1,…,v_k>$ such that $(v_i-1,v_i) ∈ E : i=1,2,...k$
- Length of a path:
	- Unweighted: number of edges
	- Weighted: sum of the edge weights
- A path between $u$ and $w$ means $w$ is reachable from $u$
---
## Representing Graphs
#### Adjacency Matrix Representation (Characteristic)
A matrix where each rows and columns refers to vertices and the value of $m_{ij}$ is the weight on the edge from vertex $i$ to vertex $j$ ($0$ or null if no edge)
- The memory requirements are $O(V^2)$
- Better if the graph is dense. Sparse representations waste memory with zeros. 
---
#### Adjacency list representation
An array, list or dictionary of lists which record, for each vertex, its adjacent vertices (with weights).
- Scalar entry for connections
- Tuple for connection + weight $(A, 5$)
- The memory requirements are $O(V+E)$
- Where $E$ is the number of edges
- Better for sparse graphs. 
- Can direct and efficient with memory. 
- Dense graphs result in repeating information of connections across both nodes. 
---
## Breadth-First Search
Given a graph $G = (V,E)$ and a source vertex $s$, breadth-first search systematically explores the edges of $G$ to discover every vertex that is reachable from $s$

Its called breadth because it explores by layers. It doesn't follow an entire trellis in one go. It achieves this using a queue system. If it finds $B$ and $C$ is explores these first, it won't explore $B$'s children before visting $C$.

It doesn't rediscover nodes, hence encodes the shortest path from the start node to all other reachable nodes.  

It produces a breadth-first tree with root s that contains all such reachable vertices

It is so-named because it expands the frontier between discovered and undiscovered vertices uniformly across the breadth of the frontier.

---
### Code Implementation
#### Initialisation
```
BFS(G=(V,E),s): 
for each vertex u ∈ V - {s}: 
	colour[u]=white 
	d[u] = ∞ 
	𝛑[u] = Null 
colour[s] = grey 
d[s] = 0 
𝝅[s] = Null 
Q=[s]
```

Starting with the adjacency matrix: 
```
Adj= {
	1:[2], 
	2:[1,3,4,5], 
	3:[5], 
	4:[5], 
	5:[2,5]
}
```

We are creating 3 data structures which will work together in the iteration phase:
- **colour**: We give nodes a colour (white, grey, black) to determine whether they have been visited. 
- **d** (distance): encodes how long the path is from the start. 
- 𝜋 (previous): The entity which precedes a node. 

`colour= {1:white, 2:white, 3:grey, 4:white, 5:white}`
`d = {1:∞, 2:∞, 3:0, 4:∞, 5:∞}`
`𝜋 = {1:Null, 2:Null, 3:Null, 4:Null, 5:Null}`

We also establish a variable $Q$ to encode the starting node.

---
#### Iteration

```
while notempty(Q): 
	u = head(Q) 
	for each v in Adj(u): 
		if colour[v] == white: 
			colour[v] = grey 
			d[v]=d[u]+1 
			𝛑[v]=u 
			Q.append(v) 
	Q.remove(u) # element u
	colour[u]=black
```

The while loop is contingent on there being something in Q. This is will break once all nodes have been visited. Q is a queue and the head element dictates what is access from the Agency matrix, for example `2:[1,3,4,5]`. The colour is checked to determine if it is new, if so it is passed into processing. The distance $d[v]$ is imputed as 1 and inherits the distance from the previous node. $𝛑[v]$ is encoded at the head element ($𝛑[v]=u$) being used for the loop. The newly discovered element ($v$) is added to the queue ($Q$). This repeats for each element in `Adj(u)`. After which, the head element $u$ is removed from the $Q$ and coloured black $colour[u]$ so highlight that it has been visit and is out of bounds. The while loop then continues a new interation with the new head of the queue ($Q$) which will be newly discovered nodes. The process ends when the final node is removed from the queue. 

---
### Breadth-first search: output
- $d$ contains the shortest distance of each vertex from $s$ 
- 𝜋 contains the predecessor of $v$ on the shortest path from $s$ to $v$
- It can be used to reconstruct the shortest paths/the breadth-first search tree if require. 
---
### Breadth-first search: analysis
- The initialisation is $O(V)$ (vertices/nodes)
- The iteration can also only happen at most $V$ times.
- In each iteration, the adjacency list for that vertex is considered. Though the elements in the vertices list may largely be blacked out. 
- Each edge is considered at most once throughout the whole process, the black/white check excludes it afterwards. 
- The iteration is $O(E)$
- running time of $BFS(G,s) = O(V+E)$

> Note, the run time is classically taught as the number of Nodes ($V$) plus the total number of edges. Leading to the complexity of $O(V+E)$. To be this feels like a big of a detraction from the usual way that complexity is computed we traditionally look at the computation and work out what the complexity scales by in the worst scale scenario. For networks, the worst case scenario is a fully connected graph where each node connected to every node apart from itself, leading to a complexity of: $O(V*(V-1))$ which can be simplified to $O(V^2)$. However, the function for `BFS(G=(V,E),s)` takes two inputs $V$ and $E$, therefore, it makes sense to demonstrate the complexity using these two values. Additionally, networks are largely fully connect, most real-world networks are sparse, thus, meaning $E$ is much closer to $V$ than to $V^2$ leading to worse case complexity being unhelpful.

---
## Depth-first search
Searches deeper in the graph whenever possible. This can be done using a recursive call to itself. 
- Running time $= O(V+E)$

```
DFS-visit(u):
	colour[u] = grey
	for each v in Adj[u]:
		if colour[v] == white:
			d[v] = d[u] + 1
			π[v] = u
			DFS-visit(v) # resursive
	colour[u] = black
```

1. **`colour[u] = grey`** Marks the current node `u` as **discovered and currently active**. We haven't finished exploring everything reachable from `u` yet—it's sitting on the recursion call stack.
2. **`for each v in Adj[u]:`** Looks at every neighbour `v` directly connected to `u`.
3. **`if colour[v] == white:`** Only explores neighbours we have **never visited before**. (If `v` is `grey` or `black`, we skip it to avoid infinite loops/cycles).
4. **`d[v] = d[u] + 1` and `π[v] = u`** Records that `v` is one step further along the current path from `u`, and that `u` is `v`'s parent/predecessor (`π`).
5. **`DFS-visit(v)` (The key difference!)** Instead of putting `v` into a queue to check later, DFS **immediately pauses** its `for` loop on `u` and dives straight into `v`. It keeps plunging deeper and deeper along one single path until it hits a dead end (a node with no `white` neighbours left).
   
6. **`colour[u] = black`** Only once the `for` loop finishes—meaning every neighbour of `u` (and everything reachable from them) has been completely explored—does `u` get marked **finished (`black`)**. Execution then returns to `u`'s parent to finish its paused `for` loop.

> The easiest way to remember DFS is to notice it uses the **exact same three dictionaries** (`colour`, `d`, `π`) and only changes **one mechanism**:
>
> - **BFS uses an explicit Queue (`Q`):** You finish looking at _all_ of `u`'s immediate neighbours first, appending them to the back of `Q`. This explores the graph **layer by layer**, guaranteeing `d[v]` is the **shortest path**.
> 
>- **DFS uses Recursion (an implicit Stack):** The instant you spot a `white` neighbour `v`, you call `DFS-visit(v)` and follow that branch all the way to the bottom before backtracking. Because it dives straight down the first branch it finds, `d[v]` is **not guaranteed to be the shortest path**—it is just the depth of `v` in the path DFS happened to take.
#### Pros and Cons
 Even though both BFS and DFS are $O(V)$ worst-case space, they behave very differently depending on the shape of the graph:
 - **BFS** stores an entire _layer_ in its queue at once. On a wide, branching tree (like a chess game tree), a single level can hold millions of nodes—blowing up RAM fast.
 - **DFS** only stores the **current path** from the root to the active node on the call stack. On a wide tree of depth $h$, it only needs $O(h)$ memory (e.g., 20 frames instead of millions of queued nodes).

> DFS distances do not encode the shortest path, instead it captures the depth of node $v$ (source). It tell us what is reachable through the colour black. It also guarantees us a route of source to leaf, even if it is not the most efficient - this is good for route finding. 

---
## Dijkstra's Algorithm
Solves the shortest paths problem in a weighted graph. It is a modification of BFS which only focuses on number of edges. 

Maintains a queue, a dictionary of distances, and a dictionary of predecessors.

Queue is all vertices not yet visited, in increasing (currently discovered) distance.

```
While queue not empty: 
	Visit vertex at front of queue, call this u. 
	Check to see if the distance of each vertex v which is adjacent to u would be shorter if the path went via u. If it is, update the distance and predecessor of v accordingly.
```
#### Example
1. Write down the lengths of the shortest paths from E, the predecessor for each vertex on the shortest path and the order in which the vertices are completed / finalised.
2. Use the result to find the shortest path from E to F.

![[graphy.png]]

---
Set up a queue from E:
- Queue: `B, D, A, G, H`
- Also track a "Completed" list which starts empty. 
---
Start at and collect all of `E` edges. 
- The queue would look like: `Queue: E, B, A, D, G, H`
- Distances would be initialised as: `Distances: A: 3, B: 1, C: inf, D: 3, E: 0, F: inf, G: 4, H: 9, I: inf`
- Relevant elements would have `E` imputed as the predecessor.
- `E` added to completed
---
`B` will be first in the queue as it has the shortest weight. We need to now complete nodes not yet visited, e.g. just `E`
- The goal here is to consider reroutes. 
- `B` connected to `D` and `A`, both is which have already been visited. 
- We want to know if `E to D` is still quicker than `E to B to D`.
- It is so we update to route to `D`.
	- Distances:` {D:2}`
	- Predecessor: `{D:B}`
- `E to B to A` isn't quicker than `E to A` so we don't do anything here. 
- The queue order needs to be updated as `D` is now closer than `A`
- `B` added to completed flow.
---
- This is a recursive function that keeps looking at possible updates. 
- Each element only needs to look at its the element that connect directly to it, recalling that their distance is the distance from the start point. Thus evaluation only need to be `Element to Start` vs `Element to previous + previous distance to Start`. 
- If anything is quicker, then its Predecessor is updated from the Start element to the the previous connecting element. 
- When we visit a new node which has unrecorded nodes, then we need to update the initialisations of the distances and predecessors. 
	- Distance needs to be the nodes distance from the start which is already recorded plus the weight of the newly discovered edge and node. 
	- The new discovered nodes predecessor is the current node. 
	- The queue needs to be updated with the new distances.
---
##### Output/Result
In the end we have fully recorded dictionary of `Distances` and `Predecessors`. To find the shortest path between say `E` to `F`, we need to work back through the `Predecessors`, as each is pointing back to the element which is optimised from the start point (`E`)
- Predecessor of F is I 
- Predecessor of I is G 
- Predecessor of G is D 
- Predecessor of D is B 
- Predecessor of B is E. 
So E, B, D, G, I, F
---
## Identifying Communities of Users
- What communities exist within this social network?
- How does identifying communities differ from similarity analysis?
### Betweenness
The betweenness of an edge $(a,b)$ is the number of pairs of nodes x and y such that the edge $(a,b)$ lies on the shortest path between x and y.

A high betweenness means that the node as an important bottleneck. Many efficient routes need to traverse it. 
- A very high betweenness score might suggest it is a bridge between two communities. 

> Number of shortest paths

![[betweenness.png]]

---
## Girvan-Newman Algorithm
The **Girvan-Newman algorithm** finds communities in a network by identifying and removing **"bridge" edges**—connections that link otherwise separate clusters together.

Instead of looking for tight groups directly, it flips the problem around: it asks _"Which edges carry the most traffic between different parts of the graph?"_ If you measure how many shortest paths pass through every edge (**edge betweenness**), the bridges between communities light up with the highest scores.

---
### The 3 Steps of Girvan-Newman
Imagine running one round starting from root **`A`** on this tiny diamond-with-a-tail graph:

```
	  A         (Level 0)
     / \
    B   C       (Level 1)
     \ /
      D         (Level 2)
      |
      E         (Level 3)
```
#### Step 1: BFS from Root `A` (Top-Down)
Run BFS starting at `A` to get the levels (`d`) and parent links (`π`):
- `A`: `d = 0`, `π = []`
- `B`: `d = 1`, `π = [A]`
- `C`: `d = 1`, `π = [A]`
- `D`: `d = 2`, `π = [B, C]` _(both `B` and `C` reach `D` at distance 2)_
- `E`: `d = 3`, `π = [D]`

> **Algorithm:** Run **BFS** $V$ times—once using each node $s \in V$ as the starting root.
> 
> **What you get:** Every node's shortest distance `d` and parent list `π` from that root, which gives you every shortest path between all pairs of nodes.
---
#### Step 2: Count Shortest Paths (Top-Down)
Label each node with the number of shortest paths from `A` to that node. The root gets **1**, and every other node is the **sum of its parents' labels**:
- `paths[A] = 1` (root)
- `paths[B] = paths[A] = 1`
- `paths[C] = paths[A] = 1`
- `paths[D] = paths[B] + paths[C] = 1 + 1 = 2`
- `paths[E] = paths[D] = 2`

> This value is used only for the denominator when splitting credit

---
#### Step 3: Push Credit Back Up the Tree (Bottom-Up)
The final step of the algorithm traverses the network starting from the leafs (the furthest nodes from the start node). Every node gets a credit representing **1 unit for itself + all credit flowing up from the edges below it**. Every edge going _up_ to a parent gets a share of the node's credit proportional to **how many shortest paths went through that parent**.
##### Leaf/Node `E`:
- Assigned a single ($1$) credit for itself
- It has no edges below is to inherit credit
##### Edge ($D,E$)
- `E` only have one edge something from it. Therefore, itself full credit is assigned to the edge. 
##### Node `D`
- Assigned a single ($1$) credit for itself
- Inherits another ($1$) credit from Edge ($D,E$)
- Total of ($2$)
##### Edges ($B,D$) & ($C,D$)
- `D` has two parents (`B` and `C`) and therefore edges coming out of it. 
- Edge `(B, D)` gets $2 \times \frac{1}{2} = \mathbf{1}$
- Edge `(C, D)` gets $2 \times \frac{1}{2} = \mathbf{1}$

> The credit distributed to edges is not calculated through even split. Instead it is assigned back on the "number of shortest paths" that a node is assigned. If one parent has 2 and the other 1, then the split is $2/3$ and $1/3$ on the inherited child value.
##### Node `B`
- Assigned a single ($1$) credit for itself
- Inherits ($1$) from Edge `(B, D)
- Total ($2$)
##### Node `C`
- Assigned a single ($1$) credit for itself
- Inherits ($1$) from Edge `(C, D)
- Total ($2$)
##### Edge $(A, B)$
- Node ($B$) only have one parent so edge $(A, B)$ inherits $(2)$ 
##### Edge $(A, C)$
- Node ($C$) only have one parent so edge $(A, C)$ inherits $(2)$ 
##### Node ($A$)
- Inherits $(2)$ from Edge $(A, B)$
- Inherits $(2)$ from Edge $(A, C)$
- Assigned a single ($1$) credit for itself
- $\text{credit}[A] = 1 + 2 + 2 = \mathbf{5}$
---
#### Repeat
repeat Steps 1–3 using **every single node** as the starting root of the BFS tree:
- Run **BFS** starting from node 1, count shortest paths, and propagate credits upward to get each edge's score for that round.
- Repeat starting from node 2, then node 3, and so on until all $V$ nodes have served as the root.
- **Sum** the credits assigned to each edge across all $V$ rounds.
- **Divide every edge's total by 2** (since in an undirected graph, every shortest path between a pair of nodes $(x, y)$ is counted once when $x$ is the root and a second time when $y$ is the root).

> Clarification!!! We are summing the edge credits, not the nodes. The node values are discarded, the edges accumulate. We are looking for important edges. This is **edge betweenness**.
> - **Node betweenness** measures how important a _person/vertex_ is as a go-between.
> - **Edge betweenness** measures how important a _connection/bridge_ is as a bottleneck between groups.

---
#### Edge Remove (Using Edge Betweeness)
The link removal happens **right after** you finish summing the scores across all starting nodes and dividing by 2. It is the outer loop of the Girvan-Newman algorithm:
- **Calculate** the final edge betweenness score for every edge in the graph (using the BFS + credit-propagation method from your notes).
- **Remove** the edge(s) with the **highest** betweenness score.
- **Recalculate** the betweenness scores on the remaining graph (because removing a bridge changes the shortest paths for everything else).
- **Repeat** Steps 2–3 until no edges are left—or until you hit the number of communities (or modularity score) you want.

As you cut the highest-scoring bridge edges, the graph splits apart into separate connected components—and those disconnected groups are your **communities**.

---
### Analysis of Girvan-Newman Algorithm
- BFS from a single vertex takes $O(E)$ time.
- The labelling steps are also $O(E)$
- So for $V$ vertices, running time is $O(VE)$
- In the worst case (for a very dense graph), $E=V^2$ so running time $= O(V^3)$
- This is unfeasible for a large graph (> 1 million users)
- Approximation to betweenness can be found by picking a random set of starting vertices. Running time $= O(E) = O(V^2)$
	- Just run on a sample of nodes. 
---
# Lab
### Notebook
### Graph Representation
- **Adjacency List (Dictionary):** Maps each node (vertex) to a list of its directly connected neighbours.
- **Weighted Graphs:** Store `(neighbour, weight)` tuples instead of just neighbour names.
---
### Breadth-First Search (BFS)
- **Purpose:** Finds the shortest paths (fewest hops) from a single `source` node in an **unweighted** graph.
- **Core Mechanism:** Uses a standard **FIFO queue** to explore layer by layer, plus three tracking dictionaries:
    - `colour`: tracks state (`white` = unvisited, `grey` = discovered/in queue, `black` = finished).
    - `distance`: stores hop count from the source (assumes every edge costs `1`).
    - `predecessor` ($\pi$): records the previous node on the shortest path.
- **Reconstructing Paths:** Start at the target node and walk backwards through the `predecessor` dictionary until reaching the source, then reverse the list
- **All-Pairs Questions (e.g., distance $> n$):** Simply re-run BFS using each node as the source once (skipping duplicate pairs in undirected graphs).
#### BFS Complexity
**BFS for 1 source node:** **$O(V + E)$**
- $O(V)$ to initialize the tracking dictionaries (`colour`, `d`, `π`) and enqueue/dequeue each reachable vertex at most once.
- $O(E)$ to scan all adjacency lists across the run (each edge is checked once in a directed graph, or twice in an undirected graph).

**Re-running BFS across all $V$ nodes (e.g., for all-pairs shortest paths or Girvan-Newman):** **$O(V(V + E))$** (which expands to **$O(V^2 + VE)$**).
- We are just running **$O(V + E)$**,  $V$ times
$$V \times O(V + E) = O(V^2 + VE)$$
##### How That Simplifies by Graph Shape
- **Sparse graph ($E \approx V$):** $O(V(V + V)) = \mathbf{O(V^2)}$
- **Dense/fully connected graph ($E \approx V^2$):** $O(V(V + V^2)) = \mathbf{O(V^3)}$
---
### Dijkstra's Algorithm
**Purpose:** The **weighted** generalisation of BFS—finds shortest paths from a single `source` when edges have **non-negative** weights.

Key Differences from BFS:
- Replaces the FIFO queue with a **priority queue** (ordered by lowest current distance) so the cheapest unvisited node is always extracted next (`extractmin`).
- Drops `colour` tracking because a node can be revisited/updated if a cheaper route is discovered later.
- **Edge Relaxation:** When visiting node `u`, check each neighbour `v`; if going through `u` yields a smaller total distance than `distance[v]`, update `distance[v]`, set `predecessor[v] = u`, and re-insert/update `v` in the priority queue.
- **Finalisation Guarantee:** Once the minimum-distance item is extracted from the queue and marked `completed`, its distance cannot be improved (because negative weights are disallowed).

> To clarify, there are two sources of "distances" whens working with Dijkstra. We have the weighted values within the network itself which are the distances between nodes. But we are maintaining and producing a dictionary of distances from each element to a source node. When looking at edge relaxation we are combining the two sources. Say we are looking at the connections from node U, if it connects to node D, we compare node D's distance from the Source S to Node U's distance from S + the weight value between U and D. It is lower, we update node D's distance to U + Edge weight and update the predecessor of D to U. 

---
### Priority Queue & Time Complexity Trade-offs
Dijkstra's total runtime is a budget of:
$$\text{Init } O(V) + V \cdot T_{\text{extractmin}} + \text{Edge scans } O(E) + E \cdot T_{\text{insert/update}}$$

|**Priority Queue Type**|**extractmin()**|**insert() / Update**|**Overall Dijkstra Time**|**Best For**|
|---|---|---|---|---|
|**Naive Sorted List**|$O(V)$|$O(V)$|$O(V^2 + EV)$|Small graphs; simple to write, but slow due to linear scans & list slicing/copying.|
|**Binary Heap**|$O(\log V)$|$O(\log V)$|$O((V + E)\log V)$|Large/sparse graphs ($E \approx V$).|
**Why Binary Heaps Give $O(\log V)$:** A binary heap is a **complete binary tree** (levels filled left-to-right), which forces its height to stay $\lfloor \log_2 V \rfloor$ instead of degenerating into a line. Operations (`sift-up` / `sift-down`) only traverse one root-to-leaf path.

**Dense vs. Sparse Note:** On sparse graphs, $O((V + E)\log V) \approx O(E \log V)$ is much faster than a naive list. On very dense graphs ($E \approx V^2$), $O(V^2 \log V)$ can actually perform slightly worse than an array-based $O(V^2)$ approach.

---
#### Naive list queue
- `extractmin` is an $O(V)$ time complexity. An array is a contigous piece of memory. Slicing and creating a new variable means that the memory needs to be reallocated and given we are taking a slice of list of nodes, this scales by $V$.
- `insert` is also $O(V)$ because its complexity scales by the number of nodes. It actually has 3 element which impact time complexity. Looping through the queue, slicing and reallocating new queuves to memory and calling `remove` which also loops through the queue. Technically this can reach upto $O(3V)$ but we drop the constant in Big O-Notation.
- Also, the loop may only traverse all $V$ in the first iteration as elements are removed (or added in Dijkstra's). However, the rate that the list dwindles is fundementally thethered to $V$, hence, the time complexity scales with $V$ always.
$$\text{Total} = \underbrace{O(V)}_{\text{init}} + \underbrace{V \cdot O(V)}_{\text{extractmin}} + \underbrace{O(E)}_{\text{edge scans}} + \underbrace{E \cdot O(V)}_{\text{insert on relax}} = O(V^2 + EV)$$
- Setup of $O(V)
- The queue init only has 1 item, the source, so its $O(1)$, nothing is being sorted
- The while loop runs scaled to $O(V)$ but every call hits `extractmin()` so costs $O(V)$, so $V \times O(V) = O(V^2)$
- The for loop is not a full nested loop of every edge $O(E)$, just the elements neighbours, but over the full run is $O(E)$. It scales by $u$ (element), therefore, is not mutlipied against the $O(V^2)$ like nested loops often are:
- In Big-O analysis, you can only multiply loop counts as $A \times B$ when the inner loop takes $B$ steps on every single iteration of the outer loop.
- Finally, insert() costs $O(V)$ per call, and it isn't multiplied by both loops—it's bounded by the total number of edge relaxations across the whole run, at most $O(E)$ times. So the total insert() cost is $E \times O(V) = O(EV)$.

> With $O(V)$ per call, you get $O(V^2 + EV)$—which is dominated by $O(EV)$ on sparse/connected graphs and $O(V^2)$ on dense ones.

---
#### Binary Tree
- `extractmin` is $O(\log V)$: Instead of slicing off index 0 and copying $n - 1$ elements, a binary heap pops the root (smallest element) and swaps the last element to the root, then "sifts down" along one branch of the tree. Because a complete binary tree of $V$ nodes has height $\approx \log_2 V$, rebalancing takes $O(\log V)$.
- insert / priority update is $O(\log V)$: A binary heap does not scan the whole queue to find an insertion spot or call a linear remove(). New/updated entries are placed at the end and "sifted up" along a single tree path (or updated via decrease-key), taking $O(\log V)$.
$$\text{Total} = \underbrace{O(V)}_{\text{init}} + \underbrace{V \cdot O(\log V)}_{\text{extractmin}} + \underbrace{O(E)}_{\text{edge scans}} + \underbrace{E \cdot O(\log V)}_{\text{insert / relax}} = O((V + E)\log V)$$

> $O(V \log V + E \log V)$ factors to $O((V + E)\log V)$.

- Setup is still $O(V)$: Initialising distance, predecessor, and completed is unchanged.
- Queue init is still $O(1)$: Starting with just (source, 0) takes constant time.
- While loop + extractmin() drops from $O(V^2)$ to $O(V \log V)$: Still $V$ extractions, just $\log V$ per pop instead of $V$.
- Edge scans stay $O(E)$ overall: Still ragged per vertex u, summing to $O(E)$ total neighbor checks—not multiplied by $V$ at every step.
- Relaxation updates drop from $O(EV)$ to $O(E \log V)$: At most $O(E)$ relaxations across the run, each costing $O(\log V)$ instead of $O(V)$.

For sparse graphs (where $E$ is close to $V$), $O(E \log V)$ is a big speedup over $O(V^2)$ or $O(EV)$. On very dense graphs (where $E \approx V^2$), $O(V^2 \log V)$ can actually be slightly worse than an array-based $O(V^2)$ implementation.

---
### Exam Practice
- Breadth first search, depth first search and Dijkstra's algorithm: Paper [[Exams/ADS_2026_2.pdf|ADS_2026_2]] **Q3 (excluding part (iii) of (a), which we'll cover next week).**
---
- Girvan Newman Algorithm: Paper [[ADS_2026_1.pdf]], **Q3**.
---
# Readings
