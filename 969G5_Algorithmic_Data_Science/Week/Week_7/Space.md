**_| [Canvas Page](https://canvas.sussex.ac.uk/courses/39278/pages/overview-and-reading-week-7?module_item_id=1685515) | [Video Lecture](https://sussex.cloud.panopto.eu/Panopto/Pages/Viewer.aspx?id=ddc606ff-3684-49f6-9c38-b50100d64e8c) |_**
This week we will spend a little bit of time discussing the concepts of space complexity and communication complexity, as other factors to consider beside time complexity in algorithmic analysis. Then we will spend most of the time on MapReduce, a prominent parallel computing paradigm.

---
#### Learning Outcomes
- Understand the concepts and workflow of the MapReduce computing paradigm.
- Use parallel processing in Python to implement small examples of MapReduce.
---
## Background Reading
- Leskovec et al, [Chapter 2](http://www.mmds.org/#book).
- [[mapreduce-osdi04.pdf |Google Map Reduce]]

---
# Lecture
- **_| [[Lecture7.pdf]] |_**
We are looking into space and communication complexities which are the other conditions of algorithm running above time complexity. 

Structure:
- Space and communication complexity
- MapReduce
- Finish of Topic 6: Locality Sensitive Hasing
---
##### Contents
1. [[#Space Complexity]]
	- [[#Relationship Between Time and Space]]
		- [[#Time as a Subset of Space]]
2. [[#Space Complexity/Memory Requirements]]
	- [[#Insert_Sort]]
	- [[#Naive Matmul]]
	- [[#MergeSort]]
		- [[#Why Time Complexity is $log_2(n)$]]
		- [[#Where does the O(n) part come from]]
3. [[#Time-Space-Tradeoff]]
4. [[#Communication Complexity]]
5. [[#MapReduce]]
6. [[#Matrix Vector Multiplication by MapReduce]]
	- [[#Map function]]
	- [[#Reduce function]]
7. [[#Matrix Multiplication in One Pass]]
	- [[#The Map Function (Replicate & Tag)]]
	- [[#The Reduce Function (Align by $j$, Multiply & Sum)]]
	- [[#Why It's 1 Pass vs. 2 Passes (The Disk I/O Difference)]]
	- [[#Map Encodes All Required Information]]
8. [[#Communication Cost Model]]
9. [[#Locality-Sensitive Hashing (LSH)]]
10. [[#LSH for a Minhash Signature]]
	- [[#The Full Pipeline]]
	- [[#How LSH Works Inside Each Band]]
	- [[#Avoiding False Negative]]
	- [[#Analysis of Banding Technique]]
11. [[#Efficient Similarity Analysis Summary]]
	- [[#Why $t$ Must Come Before LSH]]
---
### Space Complexity
Similar conceptually to time complexity, $O$-notation is used to define complexity as well. 

The space complexity of an algorithm $A:X → Y$ for input $x$ is the number of memory cells it takes to execute $A(x)$. We can refer to linear-space algorithms and polynomial-space algorithms.

For a fixed notion of size, then a space bound of $A:X→ Y$ is a function 𝑠𝑝𝑎𝑐𝑒 that for all $𝑥 ∈ 𝑋$ the memory consumption of $A(x) ≤ 𝑠𝑝𝑎𝑐𝑒(𝑠𝑖𝑧𝑒(𝑥))$

---
#### Relationship Between Time and Space
You cannot use more space than time. It has to the same or lower order polynomial. Has to be less than time complexity. 
- This is simply because it takes one unit of time to write to each memory component. 
- The O notation complexity for space will be something that grows no quicker than the O notation complexity for time.
---
##### Time as a Subset of Space
In one step of computation, a processor can write to at most one new memory cell. Therefore, for any algorithm $A$:
$$\text{Space Used} \le \text{Time Used}$$
Remember that Big-O describes **upper bounds** ("grows no faster than..."). Suppose an algorithm takes **$O(n)$ space** and **$O(n^2)$ time**

**What are its valid time bounds?** Any function growing at least as fast as $n^2$:
$$\{n^2, \; n^3, \; 2^n, \dots\}$$
**What are its valid space bounds?** Since space is only $O(n)$, _any_ function growing at least as fast as $n$ is a valid upper bound for space:
$$\{n, \; n \log n, \; n^2, \; n^3, \; 2^n, \dots\}$$
Because $\text{Space} \le \text{Time}$, **every valid upper bound on Time is automatically also a valid upper bound on Space**—plus Space also allows _smaller_ upper bounds (like $O(n)$) that wouldn't be big enough to bound Time.

Therefore, as sets of functions:
$$\text{Valid Time Bounds} \subseteq \text{Valid Space Bounds}$$
> This latter part is to clarify why confusing "the set of all possible time bounds is a subset of the set of all possible space bounds". Logically, was space is less than time, it might feel obvious to denote space as a subset of time. However, what we are talking about here is sets. The set of all possible space values has to be larger are it coveres all the same values as time but also the lower values. In formal algorithm analysis, $O(f(n))$ isn't a single number—it is a **set of functions** representing every valid ceiling (upper bound) on an algorithm's growth.
> 
> The query _"the set of all possible time bounds is a subset of the set of all possible space bounds"_, is asking: **"Which Big-O labels are legally true statements about this algorithm?"**
---
### Space Complexity/Memory Requirements
#### Insert_Sort
`insert_sort` is an asymptotic function which sorts an existing function in place. asymptotic means that it creates no new memory, just uses the existing allocation. The algorithm works by splitting the list in two and considering the left hand side as the sorted list. Time compelxity is $O(n^2)$. This is because the algo has to loop through each element in the right, unsorted list which carries time complexity of $n$. Next it has to loop through the left sorted list to check and find the place of the current element. This changes on each loop growing from 1 to n-1. This this second loop never actually traverses $n$ items, the time taken to complete must always scale by the input value of $n$ adding a second time complexity of $n$, resulting in $O(n^2)$. 

The memory complexity is capped by this. Because it is asymptotic the requirement is just scaled by the size of the input, where $a$ is memory per list item. 
$$a*n$$
---
#### Naive Matmul
The coded implementation of naive matmul contains 3 loops, one to access matrix A, another access matrix B and a third to combine the element-wise dot products. The true time complexity is $O(2n^3 + n^2)$ but simplified to $\mathbf{O(n^3)}$.
- **Multiplications:** $n^3$
- **Additions:** $n^3$ (or $n^2(n-1)$)
- **Writes to the output matrix $C$:** $n^2$

However, the full form of time complexity is really important to space complexity because it involves creating a whole new matrix ($C$). Resultantly, the memory requirement is the size of the input matrix plus the size of the output.  
$$3*a*n^2$$
- This tell is the space complexity a $n^2$ additional memory requirements. 
- We have 3 matrices sitting in memory input matrix $A$, input matrix $B$, and output matrix $C$.
- **$n^2$:** The number of elements inside each $n \times n$ matrix.
- **$a$:** The size in bytes of a single element.
$$\underbrace{a \cdot n^2}_{\text{Matrix } A} + \underbrace{a \cdot n^2}_{\text{Matrix } B} + \underbrace{a \cdot n^2}_{\text{Matrix } C} = 3 \cdot a \cdot n^2 \text{ bytes}$$

**Time Complexity:** Three nested loops give $n^3$ multiplications, $n^2(n-1)$ additions, and $n^2$ writes to $C$, totaling $2n^3 + n^2 \implies \mathbf{O(n^3)}$.

**Space Complexity:** Storing two input matrices ($A, B$) and one output matrix ($C$) of size $n \times n$ with $a$ bytes per element requires $3 \cdot a \cdot n^2$ bytes $\implies \mathbf{O(n^2)}$ total space (and $1 \cdot a \cdot n^2 \implies \mathbf{O(n^2)}$ auxiliary space for $C$).

---
### MergeSort
**Merge sort** (often written as `mergesort`) is a classic **divide-and-conquer** sorting algorithm. Instead of comparing elements in place like insertion sort, it recursively splits a list in half until every piece has 1 element (which is trivially sorted), and then zips those sorted halves back together in order.
$$T(n) = 2T\left(\frac{n}{2}\right) + T(\text{merge}(n)) = 2T\left(\frac{n}{2}\right) + n$$
1. **Divide:** Recursively split the array at its midpoint (`mid = len(arr) // 2`) until you reach subarrays of length `1`.
2. **Conquer (Merge):** Take two already-sorted subarrays (`left` and `right`) and walk through them with two pointers (`i` and `j`), repeatedly copying the smaller front element into a new output list until both halves are exhausted.

```
def merge_sort(arr):
    # Base case: a list of 0 or 1 elements is already sorted
    if len(arr) <= 1:
        return arr

    # 1. Divide: split the list into two halves
    mid = len(arr) // 2.   # floor div
    left = merge_sort(arr[:mid])
    right = merge_sort(arr[mid:])

    # 2. Conquer: merge the two sorted halves
    return merge(left, right)


def merge(left, right):
    result = []
    i = j = 0

    # Compare front elements of both lists and append the smaller one
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:  # '<=' keeps the sort stable
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1

    # Append any remaining elements from whichever list wasn't exhausted
    result.extend(left[i:])
    result.extend(right[j:])
    return result
```

| **Metric**                      | **Complexity**    | **Why?**                                                                                                                                                                                                                                              |
| ------------------------------- | ----------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Best / Average / Worst Time** | **$O(n \log n)$** | Splitting the list in half repeatedly creates **$\log_2 n$ levels** of recursion. At every level, `merge()` does one linear pass across all **$n$ elements** total. Multiplying levels $\times$ work per level gives **$O(n \log n)$** in every case. |
| **Auxiliary Space**             | **$O(n)$**        | Unlike in-place sorts (such as insertion sort's $O(1)$ space), `merge()` allocates a new `result` list of size $n$ to combine elements cleanly.                                                                                                       |
##### Key Takeaways for Exams
- **Guaranteed $O(n \log n)$:** Unlike quicksort (which can degrade to $O(n^2)$ on bad pivots) or insertion sort ($O(n^2)$), merge sort is always $O(n \log n)$—even on reverse-sorted input.
- **Stable sort:** Using `<=` in `merge()` preserves the original relative order of equal elements.
- **Trade-off:** You trade **$O(n)$ extra memory** to escape the $O(n^2)$ time bottleneck of nested-loop sorts.
---
#### Why Time Complexity is $log_2(n)$
Merge sort is a splitting algorithm and therefore you need to ask "How many times can I cut $n$ in half before I hit $1$?"
- $n=8$ need to be split 3 times to hit 1s
- $n=16$ needs to be split 4 times. 
- $\log_2(8)$? **$3$** (because $2^3 = 8$)
- $\log_2(16) = 4$ (because $2^4 = 16$)
If you start with $n$ items and halve them $k$ times, the size of each piece after $k$ splits is:
$$\frac{n}{2^k}$$
You stop splitting when each piece reaches size **$1$**:
$$\frac{n}{2^k} = 1 \implies 2^k = n$$
Solving for $k$ (the number of levels/splits) gives the definition of a base-2 logarithm:
$$k = \log_2 n$$
---
#### Where does the O(n) part come from 
Normally, identifying the $O(n)$ is the easiest and most verbose part. However, for merge sort it actually happens "after" the recursively splitting of $O(log_n)$ making it little more difficult to see. After each split, the algorithm merges the units, hitting each element in the merge, this is the $O(n)$, which it does $O(log_n)$ times. Note, that it is only the final merge that hits all $n$ elements, but as each level, the complexity of elements hit scales by $n$, hence, $O(n)$. Although, if you combine all the elements hit at each "level", you find that all $n$ elements are hit. This is most illustrative when representing the algorithm outputs as a tree/trellis.
- "$\log_2 n$ levels of recursive splitting"
- "A single `merge` call only touches all $n$ elements at the final top-level merge"
- "Tree/trellis" $\rightarrow$ "Recursion tree"
---
### Time-Space-Tradeoff
The lower possible bound on space complexity is $O(n)$. You need the orginal space to do an in-place algorithm such as insertion sort. 

> Note, this is where the notion of "Auxiliary Space (Extra Memory)" and "Total Space (Input + Extra Memory)" come in. Both `mergesort` and `intersertion` sort as considered $O(n)$ in total space but this is a little misleading. 
> 
> `insertionsort` is $O(n)$ starting memory but the auxiliary space is $O(1)$ as it doesn't need anything extra, resulting a title of $O(n)$. 
> 
> `mergesort` on the other hand starts with $O(n)$ and requires another $O(n)$ for the auxiliary buffer support making the total $n + n = 2n$. However, the constant is dropped resulting a total allocation of also only $O(n)$. 
> 
> This is why is it better to describe the space complexity in terms of auxiliary (extra) space required as here `mergesort` is $O(n)$ but `insertionsort` is $O(1)$.

However, in practise there is usually a trade-off between time and space complexity. We may use more space for a faster run time. 

Additionally some algorithms fundamentally operate disproportionately better on space than time:
- Insertion-sort sorts in place so space complexity $=𝑂(𝑛)$ and time complexity $=𝑂(𝑛^2)$
- Merge-sort creates new lists at each level of list division so a naïve implementation has space complexity $= 𝑂(𝑛*log_𝑛)$ and time complexity $= 𝑂(𝑛*log_𝑛)$.

Depending on the application there are differing reasons and limiting factors to select an algorithm. E.g. `insertion-sort` is slower but uses less space resources. 

---
### Communication Complexity
- How many packets of data need to be exchanged if processors jointly solve a problem in parallel? 
- How does this depend on the size of the problem instance?

Same algorithmic steps but choice of how many nodes to use or how to split up the data between different processors. 

**Example:**
Two users, each with their own n-bit string of elements. The goal is to compute a certain function that takes in the two strings. 1 user could send their entire package, and the other compute the function. However, what if the function was to compute the mean. Each user could compute their own mean. Then the information required to be set would only need to be the mean plus the number of elements as a weighting factor. This could be set and the other use could compute the same output. Here, less needs to be communicated. 

---
### MapReduce
MapReduce is a distributed, parallel computing paradigm—rather than a single specific algorithm—developed by Google in 2004 to index web pages at massive scale. While largely considered a legacy paradigm today (superseded by in-memory frameworks like Apache Spark), it remains foundational for understanding how large-scale data processing works across clusters of commodity machines.

**Storage & Execution Model** 
The paradigm relies on an underlying **Distributed File System** (such as GFS or HDFS), which automatically splits massive datasets—like huge text logs or large matrices—into smaller chunks and distributes them across multiple machines. Rather than moving massive amounts of data to a central processor, MapReduce pushes the computation directly to the machines holding those data chunks.

**The Two Core Functions** 
To use MapReduce, a programmer only needs to write two functions that run repeatedly across different chunks of data:
- **`map()`:** Takes a small chunk of input data, processes it, and emits intermediate `(key, value)` pairs. Many instances of the same `map()` function run in parallel across the cluster.
- **`reduce()`:** After the system automatically groups all intermediate values sharing the same key (the _Shuffle & Sort_ phase), `reduce()` takes each key and its list of values and aggregates them into a final output.

**Coordination & Fault Tolerance**
The MapReduce framework handles all the heavy lifting of parallel execution, scheduling, and worker coordination automatically. Crucially, because hardware failures are common in large clusters, the system is built to be **fault-tolerant**: if a worker node crashes mid-task, the framework detects the failure and automatically re-runs that task on another node using a replicated copy of the data chunk, ensuring the overall job still completes.

---
first MapReduce algo:
freq of words in a given book or number of text
- 1 person sit down and read everything
- distribute pages across may people and sum tallies

counting words with MapReduce:
- Chunks of the input (individual texts) are distributed to different nodes.
- A worker at each node works out the frequency of each word in its chunk
- Key-value pairs are stored in an intermediate file according to some hash function (e.g., the first letter of the word)
- Intermediate files transferred to the node responsible for those key-values pairs
- A worker at that node adds up the associated key-value pairs and produces a single file with the output
---
### Matrix Vector Multiplication by MapReduce
Suppose we have an $n * n$ matrix $M$, whose element in row $i$ and column $j$ is denoted $m_{ij}$.

Suppose we also have a vector $v$ of length $n$, whose $j^{th}$ element is $v$

Then the matrix-vector product is the vector $x$ of length $n$, whose $i^th$ element $x_i$ is given by:
$$x_i = \sum_{j=1}^{n} m_{ij} v_j$$
Simply put, MMV gives us some multiplications and some additions. 

##### Map function:
- given a chunk of matrix and vector. 
- operate on its given matrix and vector component
- applied to each individual matrix element m_{ij}  (individual matrix element m_{ij})
- yield the key-value pair (i,m_{ij}v_{j})

```
def matrixvector_mapper(i,j,m,v): 
	yield(i,m[i][j]*v[j])
```

##### Reduce function:
- sums all of the values associated with a given key - yields a pair (i,x_i)
- the key is require because matmul is rows by columns
- the key piece back together the row wise computations

```
defmatrixvector_reducer(key,valuelist):
	yield(key,sum(valuelist))
```

- In practice, a map worker will be carrying out a number of map function applications
- Each map worker will operate on a chunk of the matrix $M$ (so $M$ in its entirety does not have to be accessed by any node)
- Assuming the vector $v$ can be read into main memory, it will be read in by the map worker and then m

If the vector cannot fit into memory the vector can be chunks in accordance to the matrix. 

---
### Matrix Multiplication in One Pass
This slide describes how to multiply two full matrices $P = M \times N$ (where $p_{ik} = \sum_j m_{ij} n_{jk}$) using a **single MapReduce job ("One Pass")** instead of two separate MapReduce jobs.

The core trick is using the **output cell coordinate $(i, k)$ as the MapReduce key**, so every single element needed to compute cell $p_{ik}$ gets routed to the exact same reducer.

**Two-Pass approach (the slower alternative):** Job 1 joins $m_{ij}$ and $n_{jk}$ on shared index $j$ to multiply them, writes intermediate results to disk, and Job 2 groups by $(i, k)$ to sum them.

**One-Pass approach (this slide):** By replicating each input element across all output cells $(i, k)$ that need it during the `map` phase, we skip writing an entire intermediate MapReduce job to disk—at the cost of sending more replicated data over the network to the reducers.

---
#### The Map Function (Replicate & Tag)
Each mapper reads individual cells from $M$ and $N$ and sends copies to every output cell $(i, k)$ where that number will be used:

**For an element $m_{ij}$ from matrix $M$:**
-  In matrix multiplication, row $i$ of $M$ is multiplied against **every column $k$** of $N$ ($k = 1, 2, \dots$).
-  Therefore, $m_{ij}$ is needed to compute $p_{i1}, p_{i2}, p_{i3}, \dots$.
- The mapper emits one key-value pair for each column $k$:
$$\text{Key: } (i, k) \quad \longrightarrow \quad \text{Value: } (\text{'M'}, \; j, \; m_{ij})$$
- _Why tag `'M'` and `j`?_ Once values arrive at the reducer, the reducer needs to know which matrix the number came from (`'M'`) and its position along the dot product (`j`) so it can match $m_{ij}$ with $n_{jk}$.
        
**For an element $n_{jk}$ from matrix $N$:**
- Column $k$ of $N$ is multiplied against **every row $i$** of $M$ ($i = 1, 2, \dots$).
- Therefore, $n_{jk}$ is needed to compute $p_{1k}, p_{2k}, p_{3k}, \dots$.
- The mapper emits one key-value pair for each row $i$:
$$\text{Key: } (i, k) \quad \longrightarrow \quad \text{Value: } (\text{'N'}, \; j, \; n_{jk}) \text{[cite: 2]}$$
---
#### The Reduce Function (Align by $j$, Multiply & Sum)
Each reducer handles **one specific output cell $(i, k)$** and receives all the `'M'` and `'N'` tagged values sent to that key:
1. **Separate into two lists:** Group the incoming tuples into row $i$ from $M$ and column $k$ from $N$ using the `'M'` and `'N'` tags.
2. **Sort/align by $j$:** Sort both lists by their shared index $j$ so that $m_{i1}$ lines up with $n_{1k}$, $m_{i2}$ lines up with $n_{2k}$, and so on.
3. **Dot product:** Multiply each matching pair $(m_{ij} \times n_{jk})$ and sum all the products together to produce the final single entry $p_{ik}$[cite: 2]:
$$p_{ik} = \sum_{j} m_{ij} n_{jk}$$
---
#### Why It's 1 Pass vs. 2 Passes (The Disk I/O Difference)
**2-Pass Approach (Two separate MapReduce jobs):**
1. **Pass 1 (Job 1):** Map reads $M$ and $N$ from disk (Distributed File System) $\rightarrow$ Shuffle groups by shared index $j$ $\rightarrow$ Reduce multiplies $m_{ij} \times n_{jk}$ and **writes every individual product back out to the Distributed File System (disk)**.
2. **Pass 2 (Job 2):** A brand-new Map job reads all those intermediate products **back off disk** $\rightarrow$ Shuffle groups by $(i, k)$ $\rightarrow$ Reduce sums them up and writes the final matrix to disk.

**1-Pass Approach (One single MapReduce job):**
- Map reads $M$ and $N$ from disk **once** $\rightarrow$ Shuffle groups directly by $(i, k)$ and emits replicated key-value pairs over the network $\rightarrow$ Reduce performs **both** the multiplication ($m_{ij} \times n_{jk}$) and the summation ($\sum_j$) in RAM during that single `reduce()` call, then writes the final answer to disk.

> In distributed systems, **reading from and writing to disk across a cluster is the biggest bottleneck**. Combining both mathematical steps into a single `reduce()` function eliminates an entire extra round of disk writes, cluster scheduling, and disk reads—trading higher network traffic (replicating elements in `map`) to save an entire second pass over disk.

The **2-pass approach interacts with the Distributed File System (DFS) 4 times total** (2 reads and 2 writes)—double the 2 interactions of the 1-pass approach.

| **Approach** | **DFS Reads** | **DFS Writes** | **Total DFS Interactions** | **Trade-off**                                                                                                                          |
| ------------ | ------------- | -------------- | -------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| **1-Pass**   | 1             | 1              | **2**                      | Replicates input elements in Map (higher network/reducer memory load), but avoids writing/reading $n^3$ intermediate products to disk. |
| **2-Pass**   | 2             | 2              | **4**                      | Less memory per reducer, but pays the heavy disk I/O penalty of writing and re-reading an $O(n^3)$ intermediate file between jobs.     |

---
#### Map Encodes All Required Information
Suppose we are multiplying two small $2 \times 2$ matrices $P = M \times N$ (so $i \in \{1, 2\}$, $j \in \{1, 2\}$, and $k \in \{1, 2\}$):
$$M = \begin{pmatrix} 1 & 2 \\ 3 & 4 \end{pmatrix}, \quad N = \begin{pmatrix} 5 & 6 \\ 7 & 8 \end{pmatrix}$$
Each non-zero cell is read by a mapper as an individual entry and stored in dfs:
- From $M$: $m_{1,1} = 1$, $m_{1,2} = 2$, $m_{2,1} = 3$, $m_{2,2} = 4$
- From $N$: $n_{1,1} = 5$, $n_{1,2} = 6$, $n_{2,1} = 7$, $n_{2,2} = 8$

`map()` Output (Key-Value Pairs):
- Every $m_{ij}$ gets duplicated across all columns $k \in \{1, 2\}$ as `((i, k), ('M', j, m_ij))`.
- Every $n_{jk}$ gets duplicated across all rows $i \in \{1, 2\}$ as `((i, k), ('N', j, n_jk))`
- The middle value is the list organiser, the final value is the actual value itself. 

The reducer function receives something like `((2, 1), ('M', 2, 4))`:
- **`(2, 1)` (Key):** Deliver this to the reducer computing output cell **$P_{2,1}$** (row 2, col 1).
- **`'M'`:** It came from matrix **$M$**.
- **`2` (Index $j$):** It belongs in slot **$j = 2$** of the dot product (so multiply it with whichever `'N'` tuple also has $j = 2$).
- **`4` (Value $m_{2,2}$):** The actual scalar number from $M$ is **$4$**.

> `j` is compiled in columns/thats. The map reads a column column of index j and packed away the value. it does the same for row j of the other matrix. These indices map, hence it is easy to compile them together do the computation in the reducer. 

The reducer never touches the original matrices $M$ or $N$—it just takes the pre-packaged numbers delivered to its key, matches up the tuples that share the same $j$, multiplies their values together, and sums them up.

---
### Communication Cost Model
In MapReduce, **communication cost** measures the total volume of data transmitted across the network between worker nodes (and read from/written to the Distributed File System). Formally, the communication cost of a single task is defined as the **size of the input to that task**, and the total communication cost of an algorithm is the **sum of the communication costs across all tasks** (both mappers and reducers). Because moving data over a network is far slower than local CPU computation, communication cost usually dominates the real-world efficiency of a MapReduce algorithm.

**1-Pass vs. 2-Pass Matrix Multiplication Trade-Off** 
Although 1-pass matrix multiplication requires fewer MapReduce jobs (passes), **2-pass matrix multiplication actually achieves a lower overall communication cost** in most cases (especially for large or dense matrices). In the 1-pass approach, the `map` phase must replicate every element of $M$ and $N$ many times over the network ($O(n^3)$ total data sent to reducers), whereas the 2-pass approach takes more steps (two jobs) but avoids heavy element replication—transmitting less total data between nodes across the two stages.

> The computation in the map of the 2-pass is essentially compressing the data. There is less data to transfer over. 

> This is also highlighting a real work trade-off between Disk I/O and Network Shuffle. In a naive 2-pass implementation without combiners, Pass 1 writes **$n^3$** intermediate products to the Distributed File System (DFS), and Pass 2's mappers have to read all **$n^3$** of them back in as task inputs—which would make naive 2-pass cost $O(n^3)$ just like 1-pass!
> 
> Why 2-Pass wins in practice (and in textbook comparisons):
> - Pass 2 is just addition (which is associative and commutative), Pass 1's reducers or Pass 2's mappers can sum local partial products _in memory_ before sending them across the network to Pass 2's reducers, keeping the cross-network shuffle to **$O(n^2)$** instead of $O(n^3)$.
> - Most real matrices (like web graphs) are mostly zeros. In 1-pass, every non-zero element in $M$ is blindly duplicated $n$ times even if the matching entry in $N$ is zero! In 2-pass, Pass 1 joins on shared index $j$ and **only produces an intermediate entry when _both_ $m_{ij}$ and $n_{jk}$ are non-zero**—dramatically shrinking the intermediate data saved between passes.
> - **Disk space is cheap; Reducer RAM & Network Shuffle are tight:** Saving intermediate files to DFS spreads the data across cheap hard drives across the entire cluster, whereas 1-pass forces $2n$ elements for _every_ cell into a single reducer's RAM and network pipe all at once.

Saving intermediate data to DFS is cheap distributed storage (and shrinks dramatically when matrices are sparse or combined locally), whereas 1-pass forces massive $O(n^3)$ network replication upfront regardless of whether elements even pair up


> Note, the task is not to completely minimise communication cost because this would just be parallel computing. 
---
### Locality-Sensitive Hashing (LSH)
A technique for efficiently finding nearest neighbours without computing all-pairs similarities.

General approach is to hash items several times in such a way that similar items are more likely to be hashed to the same bucket than dissimilar item
- Any pair hashed to the same bucket for any of the hashings is then considered a candidate pair
- Only compute similarities for candidate pairs.
- There will be false positives but these will be found whilst computing similarities
- There will be false negatives (candidate pairs completely missed) – need to minimise these as no way of recovering them.
---
### LSH for a Minhash Signature
Divide matrix up into row bands. Columns which are identical in the rows of a particular band must be hashed to the same bucket for that band.

In the matrix shown, the **already-computed Minhash Signature Matrix** (where each row is the result of a previous minhash function, and each column `C1`–`C5` is a document/item).

---
#### The Full Pipeline
1. **Characteristic Matrix (Previous Step):** Started with a huge binary (`0`/`1`) matrix of shingles vs. documents.
2. **Minhash Signature Matrix (Current View):** Ran $k$ minhash functions (here $k = 12$ rows) on the characteristic matrix to compress each document (`C1` to `C5`) into a short column of integer minhash values (like `4, 1, 0` at the top of `C1`).
3. **LSH Banding (This Slide):** Now you slice that **signature matrix** horizontally into **$b$ bands** of **$r$ rows each** (here, $b = 4$ bands of $r = 3$ rows each).

| Band       | C1  | C2  | C3  | C4  | C5  |
| :--------- | :-: | :-: | :-: | :-: | :-: |
| **band 1** |  4  |  3  |  1  |  3  |  1  |
|            |  1  |  2  |  1  |  1  |  1  |
|            |  0  |  1  |  3  |  1  |  3  |
| **band 2** |     |     |     |     |     |
|            |     |     |     |     |     |
|            |     |     |     |     |     |

---
#### How LSH Works Inside Each Band
You take **one band at a time** (say, **band 1**, which is the top 3 rows of the signature matrix) and look at the 3-number vertical slice for each column inside band 1:
- `C1` = `[4, 1, 0]`
- `C2` = `[3, 2, 1]`
- **`C3` = `[1, 1, 3]`**
- `C4` = `[3, 1, 1]`
- **`C5` = `[1, 1, 3]`**

**Hashing the Band Slice:** You pass each column's 3-number slice into a single standard hash function for that band (not $r$ separate hash functions—just 1 hash function per band that takes the whole $r$-tuple as input)

**Finding Candidate Pairs:** Because `C3` and `C5` have the **exact same 3 numbers** `[1, 1, 3]` in band 1, they are guaranteed to hash to the exact same bucket. That collision flags `(C3, C5)` as a **candidate pair** to check closely later.

The assumption is that these signatures are similar documents. However, the initial hashing signatures could collide creating the same band vectors by coincidence. Or in this LSH part, two different 3-number tuples happened to collide in the hash table—both produce false positives, which are filtered out by checking the true similarity of candidate pairs afterward.

---
#### Avoiding False Negative
What we truly want to avoid is vectors which are similar but are not picked up through this banding and hashing process. A false negative doesn't make it to the Jaccard Similarity check so we need to avoid this.

---
#### Analysis of Banding Technique
The threshold Jaccard similarity at which it becomes likely that the pair will become a candidate depends on $b$ and $r$.
- Where $b$ is the number of bands and $r$ is the total number of rows. 

If a band has more rows, the accuracy needed to create collisions in a hash function is elevated (as the vector is much large). Additionally, larger bands (row-wise) reduce the total number of bands resulting in less opportunities to find matches. 
- Conversely, small bands have more chance of colliding and more total opportunities. 

An approximation to the threshold (where Prob$=1/2$) is threshold similarity $=(1/b)^{1/r}$

Suppose we use $b$ bands of $r$ rows each and that a particular pair of documents have Jaccard similarity $s$
- $P($sigs agree in all rows of a particular band$) = s^r$
- P(sigs do not agree in all rows of a particular band$) = 1 – s^r$
- P(sigs do not agree in all rows of any band$) = (1 – s^r)^b$
- P(sigs agree in all rows of at least one band$) = 1-(1-s^r)^b$
---
### Efficient Similarity Analysis: Summary
1. Construct a characteristic matrix: 
	- columns are population members e.g. documents, customers 
	- rows are items, e.g. hashed k-shingles, items for sale 
2. Compute $m$ minhash signatures. 

> Jaccard similarity of $C_i$ and $C_j$ is approximately the proportion of minhash signatures which agree in column $i$ and column $j$

3. Choose a similarity threshold, $t$
4. Construct candidate pairs by applying LSH 
5. Compute similarities for candidate pairs from minhash signatures 
6. Check similarity for a few original documents (to verify nothing went wrong).
---
#### Why $t$ Must Come Before LSH
You choose the similarity threshold $t$ _before_ running LSH because **$t$ determines how you slice the signature matrix into bands ($b$) and rows ($r$)**.
- Selecting the number of bands and rows within the bands is not an arbitrary choice. 

In LSH, the probability that two documents with true Jaccard similarity $s$ become a candidate pair (by matching in at least one band) follows an S-curve
$$P(\text{candidate}) = 1 - (1 - s^r)^b$$
The steep "jump" (inflection point) of that S-curve—where pairs suddenly go from almost never colliding to almost always colliding—happens right around the threshold:
$$t \approx \left(\frac{1}{b}\right)^{1/r}$$
Because you already fixed your signature length $m = b \times r$, picking $t$ first lets you solve for the exact $(b, r)$ split that tunes the LSH "filter" to your target similarity:
- **High threshold (e.g., $t = 0.8$ — only want near-duplicates):** You choose **more rows per band ($r$ is larger)** and fewer bands ($b$ is smaller). Making $r$ large makes it harder for two columns to match across an entire band, filtering out everything below $0.8$.
- **Low threshold (e.g., $t = 0.3$ — want loosely similar items too):** You choose **fewer rows per band ($r$ is smaller)** and more bands ($b$ is larger), making it much easier for two columns to collide in at least one band.

> Since LSH is probabilistic (the S-curve isn't a vertical wall, plus accidental hash collisions happen), you compute the actual estimated similarity for the candidate pairs and keep only the ones that genuinely satisfy $\text{sim} \ge t$.


---
# Lab
#### Notebook (MapReduce)
##### **1. Programming Model vs. Parallel Execution**
**MapReduce is a logical paradigm**, not inherently parallel. It structures computation into three universal steps:
1. **Map:** Transform each independent input item into `(key, value)` pairs.
2. **Shuffle / Group by Key:** Collect all values that share the same `key` together.
3. **Reduce:** Aggregate each key's list of values into the final output.
**Parallelism is an execution choice.** Because each `map` and `reduce` task operates independently without sharing state, the exact same logic can run sequentially on a single core or in parallel across multiple CPU cores or a distributed cluster.
##### 2. Generic Framework vs. Task-Specific Logic
- The MapReduce engine itself (like `map_reduce()` or `map_reduce_parallel()`) is **generic**—it handles looping, grouping by key, and managing worker pools.
- **Compartmentalization happens in your `mapper` and `reducer` functions.** You define the independent unit of work in `mapper` and the aggregation boundary via your choice of `key`. Once expressed this way, you never need to rewrite the underlying engine to solve a new problem (word count, matrix multiplication, etc.).
##### 3. Practical Parallelism & Overhead Trade-offs
- **Process spawning and IPC (pickling) are expensive.** Moving data between separate worker processes requires serializing inputs and intermediate results, sending them across inter-process pipes, and reconstructing them.
- **When parallelism hurts:** On small datasets, the overhead of creating processes and copying data far outweighs the actual computation time—making a simple sequential loop much faster than a multi-process pool (even with only 1 worker per stage).
- **Optimal worker count:** For CPU-bound tasks, performance typically peaks near the machine's physical core count; adding extra workers beyond that introduces context-switching and management overhead that slows execution down.
##### 4. Python `multiprocessing` Constraints
Because Python's `multiprocessing.Pool` must serialize (**pickle**) functions and data to share them across worker processes:
- Mappers and reducers must return standard **lists** instead of using `yield` **generators**.
- Worker functions generally need to live in an importable `.py` module (e.g., `defs.py`) rather than inside a Jupyter notebook cell.
---
#### Exam
Option 1: Question 2 from the following paper, on sorting algorithms, time complexity calculations and the time-space trade-off.
- [[Week/Week_7/Files/Exam/ads1-1920.pdf]]
- [[Week/Week_7/Files/Exam/ADS_Jan2020_solutions.pdf]]
---
Option 2: Question 1 from the following paper, on processes, heaps and threads
- [[ADS_2026_2 (1).pdf]]
- [[Week/Week_6/Files/Exam/ADS_2026_solutions2.pdf]]
---
# Readings
